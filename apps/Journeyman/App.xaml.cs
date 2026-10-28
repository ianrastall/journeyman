using Microsoft.UI.Xaml;
using System.Runtime.InteropServices;
namespace Journeyman;
public partial class App : Application
{
    private Window? _window;
    internal static Preferences Preferences { get; private set; } = null!;
    internal static Jupiter.UI.ThemeService Themes { get; private set; } = null!;
    internal static Jupiter.UI.AccentService Accent { get; private set; } = null!;
    public App() { InitializeComponent(); UnhandledException += (_, e) => Log(e.Exception); }
    protected override void OnLaunched(LaunchActivatedEventArgs args)
    {
        try {
            SetCurrentProcessExplicitAppUserModelID("Jupiter.Journeyman");
            Preferences = Preferences.Load(); Themes = new(Preferences); Accent = new(Preferences);
            _window = new MainWindow(); _window.Activate();
        } catch (Exception e) { Log(e); throw; }
    }
    internal static void Log(Exception e) { try { Directory.CreateDirectory(Preferences.DirectoryPath); File.AppendAllText(Path.Combine(Preferences.DirectoryPath,"errors.log"), $"{DateTimeOffset.Now:O} {e}\n"); } catch { } }
    [LibraryImport("shell32.dll", StringMarshalling = StringMarshalling.Utf16)] private static partial int SetCurrentProcessExplicitAppUserModelID(string id);
}
