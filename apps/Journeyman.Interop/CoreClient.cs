using System.Runtime.InteropServices;
using Google.Protobuf;
using Microsoft.Win32.SafeHandles;
using Journeyman.Protocol;

namespace Journeyman.Interop;

internal static unsafe partial class Native
{
    private const string Dll = "journeyman_desktop";
    [LibraryImport(Dll)] internal static partial uint jm_abi_version();
    [LibraryImport(Dll)] internal static partial uint jm_create(out nint handle);
    [LibraryImport(Dll)] internal static partial uint jm_call(SessionHandle session, byte* bytes, nuint length, out nint result);
    [LibraryImport(Dll)] internal static partial void jm_cancel(SessionHandle session);
    [LibraryImport(Dll)] internal static partial uint jm_result_bytes(ResultHandle result, out nint bytes, out nuint length);
    [LibraryImport(Dll)] internal static partial void jm_result_free(nint result);
    [LibraryImport(Dll)] internal static partial void jm_destroy(nint session);
}
internal sealed class SessionHandle : SafeHandleZeroOrMinusOneIsInvalid
{
    internal SessionHandle(nint value) : base(true) => SetHandle(value);
    protected override bool ReleaseHandle() { Native.jm_destroy(handle); return true; }
}
internal sealed class ResultHandle : SafeHandleZeroOrMinusOneIsInvalid
{
    internal ResultHandle(nint value) : base(true) => SetHandle(value);
    protected override bool ReleaseHandle() { Native.jm_result_free(handle); return true; }
}

// Calls may move between pool threads but never overlap. Cancel has an independent native lock.
public sealed class CoreClient : IDisposable
{
    private readonly SessionHandle _session;
    private readonly SemaphoreSlim _gate = new(1);
    public CoreClient()
    {
        if (Native.jm_abi_version() != 1) throw new InvalidOperationException("Journeyman core version does not match this application.");
        if (Native.jm_create(out var handle) != 0) throw new InvalidOperationException("Could not create the campaign core.");
        _session = new(handle);
    }
    public async Task<Response> CallAsync(Request request)
    {
        await _gate.WaitAsync();
        try { return await Task.Run(() => Call(request)); }
        finally { _gate.Release(); }
    }
    private unsafe Response Call(Request request)
    {
        ObjectDisposedException.ThrowIf(_session.IsClosed, this);
        request.SchemaVersion = 1;
        if (request.RequestId.Length == 0) request.RequestId = Guid.NewGuid().ToString("N");
        var bytes = request.ToByteArray();
        fixed (byte* data = bytes)
        {
            var status = Native.jm_call(_session, data, (nuint)bytes.Length, out var value);
            using var result = new ResultHandle(value);
            if (status != 0 || result.IsInvalid) throw new InvalidOperationException($"Campaign core call failed ({status}).");
            if (Native.jm_result_bytes(result, out var pointer, out var length) != 0 || length > 16 * 1024 * 1024)
                throw new InvalidOperationException("Campaign core returned an invalid result.");
            var response = Response.Parser.ParseFrom(new ReadOnlySpan<byte>((void*)pointer, checked((int)length)));
            if (response.RequestId != request.RequestId) throw new InvalidOperationException("Campaign response ID mismatch.");
            return response;
        }
    }
    public void Cancel() { if (!_session.IsClosed) Native.jm_cancel(_session); }
    // The window waits for its current operation before deterministic disposal.
    public void Dispose() { _session.Dispose(); _gate.Dispose(); }
}
