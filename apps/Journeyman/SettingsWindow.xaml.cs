using Microsoft.UI.Xaml;
using Windows.Graphics;
using System.Runtime.InteropServices;
namespace Journeyman;
public sealed partial class SettingsWindow : Window
{
    public SettingsWindow(Microsoft.UI.WindowId owner) {
        InitializeComponent(); App.Themes.Attach(this); App.Accent.Attach(Root);
        ThemeSetting.Service = App.Themes; AccentSetting.Service = App.Accent;
        UseDm.IsChecked = App.Preferences.UseLocalDm; Endpoint.Text = App.Preferences.Endpoint; Model.Text = App.Preferences.Model;
        var work = Microsoft.UI.Windowing.DisplayArea.GetFromWindowId(owner, Microsoft.UI.Windowing.DisplayAreaFallback.Nearest).WorkArea;
        var scale = GetDpiForWindow(Microsoft.UI.Win32Interop.GetWindowFromWindowId(owner))/96.0;
        var w=Math.Min((int)(720*scale),work.Width); var h=Math.Min((int)(720*scale),work.Height);
        AppWindow.MoveAndResize(new RectInt32(work.X+(work.Width-w)/2,work.Y+(work.Height-h)/2,w,h));
        if (AppWindow.Presenter is Microsoft.UI.Windowing.OverlappedPresenter presenter) {
            presenter.PreferredMinimumWidth=Math.Min((int)(560*scale),work.Width); presenter.PreferredMinimumHeight=Math.Min((int)(480*scale),work.Height);
        }
    }
    private void Save_Click(object sender, RoutedEventArgs e) {
        if (!Uri.TryCreate(Endpoint.Text.Trim(),UriKind.Absolute,out var uri) || uri.Scheme != "http" || !uri.IsLoopback || uri.AbsolutePath != "/v1/chat/completions" || uri.UserInfo.Length > 0 || uri.Query.Length > 0 || uri.Fragment.Length > 0 || string.IsNullOrWhiteSpace(Model.Text)) {
            Error.Text = "Use an HTTP loopback /v1/chat/completions endpoint and a model name."; return;
        }
        App.Preferences.UseLocalDm=UseDm.IsChecked == true; App.Preferences.Endpoint=Endpoint.Text.Trim(); App.Preferences.Model=Model.Text.Trim();
        try { App.Preferences.Save(); Error.Text="Local DM settings saved."; } catch(Exception ex) { Error.Text=ex.Message; }
    }
    [LibraryImport("user32.dll")] private static partial uint GetDpiForWindow(nint hwnd);
}
