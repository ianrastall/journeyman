using CommunityToolkit.Mvvm.ComponentModel;
using Journeyman.Protocol;
namespace Journeyman;
public sealed class WorkspaceState : ObservableObject
{
    private string _path = "";
    private Snapshot? _snapshot;
    public string Path { get => _path; set => SetProperty(ref _path, value); }
    public Snapshot? Snapshot { get => _snapshot; set => SetProperty(ref _snapshot, value); }
}
