using Journeyman.Interop;
using Journeyman.Protocol;
using Microsoft.UI.Windowing;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using Windows.Graphics;
using Windows.Storage.Pickers;
using Windows.System;
using System.Runtime.InteropServices;
using Operation = Journeyman.Protocol.Request.Types.Operation;

namespace Journeyman;
public sealed partial class MainWindow : Window
{
    private readonly CoreClient _core = new();
    private readonly WorkspaceState _state = new();
    private bool _busy, _rendering, _closing;
    private SettingsWindow? _settings;
    public MainWindow()
    {
        InitializeComponent();
        Root.KeyboardAcceleratorPlacementMode = KeyboardAcceleratorPlacementMode.Hidden;
        App.Themes.Attach(this); App.Accent.Attach(Root);
        RestoreWindow();
        AppWindow.Changed += (_, _) => SaveWindow();
        AppWindow.Closing += (_, e) => { if (_busy) { e.Cancel = true; _closing = true; _core.Cancel(); Status.Text = "Waiting for the current request to finish…"; } };
        Closed += (_, _) => { SaveWindow(); _settings?.Close(); _core.Dispose(); };
        AddShortcut(VirtualKey.N, New_Click); AddShortcut(VirtualKey.O, Open_Click);
        AddShortcut((VirtualKey)188, Settings_Click);
        AddShortcut(VirtualKey.F5, Refresh_Click, false); AddShortcut(VirtualKey.F1, Help_Click, false);
        Root.Loaded += async (_, _) => {
            UpdateEnabled();
            var path = App.Preferences.LastCampaign;
            if (path.Length > 0 && File.Exists(path)) await OpenCampaign(path);
        };
        Actions.SelectionChanged += (_, _) => ActionDetail.Text = (Actions.SelectedItem as LegalAction)?.Description ?? "";
    }
    private void AddShortcut(VirtualKey key, RoutedEventHandler handler, bool control = true)
    {
        var shortcut = new KeyboardAccelerator { Key = key, Modifiers = control ? VirtualKeyModifiers.Control : VirtualKeyModifiers.None };
        shortcut.Invoked += (_, e) => { e.Handled = true; if (!_busy) handler(this, new RoutedEventArgs()); };
        Root.KeyboardAccelerators.Add(shortcut);
    }
    private Request Request(Operation operation) => new() {
        Operation = operation, Path = _state.Path, Actor = _state.Snapshot?.Actor ?? "",
        Revision = _state.Snapshot?.Revision ?? 0, Endpoint = App.Preferences.Endpoint, Model = App.Preferences.Model
    };
    private void UpdateEnabled()
    {
        var open = _state.Snapshot is not null;
        Menus.IsEnabled = !_busy; Intent.IsEnabled = open && !_busy;
        Party.IsEnabled = open && !_busy && (_state.Snapshot!.Combat.Length == 0 || _state.Snapshot.Combat.StartsWith("Training:"));
        Actions.IsEnabled = open && !_busy;
        InterpretButton.IsEnabled = open && !_busy && App.Preferences.UseLocalDm;
        ActionButton.IsEnabled = open && !_busy && Actions.Items.Count > 0;
        ConfirmButton.IsEnabled = !_busy; DiscardButton.IsEnabled = !_busy; CancelButton.IsEnabled = _busy; Progress.IsActive = _busy;
    }
    private void ShowError(string message) { Notice.Title = "Campaign action unavailable"; Notice.Message = message; Notice.Severity = InfoBarSeverity.Warning; Notice.IsOpen = true; }
    private async Task<Response?> Run(Request q, bool narrate = false)
    {
        if (_busy) return null;
        _busy = true; UpdateEnabled(); Notice.IsOpen = false; Status.Text = q.Operation == Operation.Interpret ? "Interpreting intent…" : "Updating campaign…";
        try {
            var r = await _core.CallAsync(q);
            if (r.Error.Length > 0) { ShowError(r.Error); Status.Text = "Request did not complete."; return r; }
            if (r.Snapshot is not null) { _state.Path = q.Path; Render(r.Snapshot); }
            ProposalPanel.Visibility = r.Proposal.Length > 0 ? Visibility.Visible : Visibility.Collapsed;
            ProposalText.Text = r.Proposal;
            if (r.Clarification.Length > 0) { Notice.Title = "Clarify your intent"; Notice.Message = r.Clarification; Notice.Severity = InfoBarSeverity.Informational; Notice.IsOpen = true; }
            if (r.Unsupported.Length > 0) { Notice.Title = "Unsupported intent"; Notice.Message = r.Unsupported; Notice.Severity = InfoBarSeverity.Informational; Notice.IsOpen = true; }
            Status.Text = r.CommittedReceiptId.Length > 0 ? "Action saved." : "Ready";
            if (narrate && r.CommittedReceiptId.Length > 0 && App.Preferences.UseLocalDm && !_closing) {
                Status.Text = "Action saved. Generating optional narration…";
                var n = Request(Operation.Narrate); n.ReceiptId = r.CommittedReceiptId;
                var prose = await _core.CallAsync(n);
                if (prose.Snapshot is not null) Render(prose.Snapshot);
                if (prose.Error.Length > 0) { ShowError("The action was saved. Optional narration is unavailable: " + prose.Error); }
                Status.Text = "Action saved.";
            }
            return r;
        } catch (Exception e) { App.Log(e); ShowError(e.Message + " Reopen the campaign to inspect its saved record."); Status.Text = "Request did not complete."; return null; }
        finally { _busy = false; UpdateEnabled(); if (_closing) Close(); }
    }
    private void Render(Snapshot s)
    {
        _rendering = true;
        try {
            _state.Snapshot = s;
            var name = System.IO.Path.GetFileNameWithoutExtension(_state.Path);
            if (name.Length > 33 && name[^33] == '-' && Guid.TryParseExact(name[^32..], "N", out _)) name = name[..^33];
            Title = $"{name} - Journeyman";
            LocationHeading.Text = s.Location + (s.Complete ? " · Task complete" : "");
            LocationDescription.Text = s.Description; Objective.Text = s.Objective; Combat.Text = s.Combat; Pending.Text = s.Pending;
            Combat.Visibility = s.Combat.Length > 0 ? Visibility.Visible : Visibility.Collapsed;
            Pending.Visibility = s.Pending.Length > 0 ? Visibility.Visible : Visibility.Collapsed;
            Inventory.Text = s.Inventory.Count == 0 ? "Empty" : string.Join("\n", s.Inventory);
            Party.ItemsSource = s.Party; Party.SelectedValue = s.Actor; Party.IsEnabled = s.Combat.Length == 0 || s.Combat.StartsWith("Training:");
            PartyDetails.ItemsSource = s.Party; Actions.ItemsSource = s.Actions; Actions.SelectedIndex = s.Actions.Count > 0 ? 0 : -1;
            Journal.ItemsSource = s.Journal; if (s.Journal.Count > 0) Journal.ScrollIntoView(s.Journal[^1]);
            App.Preferences.LastCampaign = _state.Path; App.Preferences.Save();
        } finally { _rendering = false; }
    }
    private async Task OpenCampaign(string path) {
        var q = Request(Operation.Query); q.Path = path; q.Actor = "";
        await Run(q);
    }
    private async void New_Click(object sender, RoutedEventArgs e)
    {
        if (_busy) return;
        var name = new TextBox { Header = "Campaign name", Text = "Observatory", MaxLength = 80 };
        var dialog = new ContentDialog { Title = "New campaign", Content = name, PrimaryButtonText = "Create campaign", CloseButtonText = "Cancel", DefaultButton = ContentDialogButton.Primary, XamlRoot = Root.XamlRoot };
        App.Themes.Attach(dialog); App.Accent.Attach(dialog);
        if (await dialog.ShowAsync() != ContentDialogResult.Primary) return;
        var label = name.Text.Trim();
        if (label.Length == 0 || label.IndexOfAny(System.IO.Path.GetInvalidFileNameChars()) >= 0) { ShowError("Enter a campaign name without filename punctuation."); return; }
        var dir = System.IO.Path.Combine(Preferences.DirectoryPath, "Campaigns"); Directory.CreateDirectory(dir);
        var q = Request(Operation.Create); q.Path = System.IO.Path.Combine(dir, $"{label}-{Guid.NewGuid():N}.sqlite"); q.Actor = ""; q.Seed = 42;
        await Run(q);
    }
    private async void Open_Click(object sender, RoutedEventArgs e)
    {
        if (_busy) return;
        try {
            var picker = new FileOpenPicker(); WinRT.Interop.InitializeWithWindow.Initialize(picker, WinRT.Interop.WindowNative.GetWindowHandle(this));
            picker.FileTypeFilter.Add(".sqlite"); picker.FileTypeFilter.Add(".db");
            var file = await picker.PickSingleFileAsync(); if (file is not null) await OpenCampaign(file.Path);
        } catch (Exception ex) { ShowError(ex.Message); }
    }
    private async void Refresh_Click(object sender, RoutedEventArgs e) { if (!_busy && _state.Path.Length > 0) { var q = Request(Operation.Query); q.Actor = ""; await Run(q); } }
    private async void Party_Changed(object sender, SelectionChangedEventArgs e) {
        if (_rendering || _busy || Party.SelectedValue is not string id) return;
        var q = Request(Operation.Query); q.Actor = id; await Run(q);
    }
    private async void Action_Click(object sender, RoutedEventArgs e) {
        if (_busy || Actions.SelectedItem is not LegalAction a) return;
        ProposalPanel.Visibility = Visibility.Collapsed;
        var q = Request(Operation.Execute); q.ActionId = a.Id; await Run(q, true);
    }
    private async void Interpret_Click(object sender, RoutedEventArgs e) {
        if (_busy || _state.Snapshot is null) return;
        if (!App.Preferences.UseLocalDm) { ShowError("Enable the local DM in File > Settings to interpret intent."); return; }
        if (string.IsNullOrWhiteSpace(Intent.Text)) { ShowError("Describe an action first."); return; }
        var q = Request(Operation.Interpret); q.Intent = Intent.Text; await Run(q);
    }
    private async void Confirm_Click(object sender, RoutedEventArgs e) { if (!_busy && ProposalPanel.Visibility == Visibility.Visible) await Run(Request(Operation.Confirm), true); }
    private async void Discard_Click(object sender, RoutedEventArgs e) { if (!_busy) await Run(Request(Operation.Discard)); }
    private void Cancel_Click(object sender, RoutedEventArgs e) { if (_busy) { _core.Cancel(); Status.Text = "Cancelling request…"; } }
    private void Exit_Click(object sender, RoutedEventArgs e) => Close();
    private void Settings_Click(object sender, RoutedEventArgs e) {
        if (_busy) return;
        if (_settings is null) { _settings = new SettingsWindow(AppWindow.Id); _settings.Closed += (_, _) => { _settings = null; UpdateEnabled(); }; }
        _settings.Activate();
    }
    private async Task ShowHelp(string title, string text) {
        var content = new TextBlock { Text = text, TextWrapping = TextWrapping.Wrap, Style = (Style)Application.Current.Resources["JupiterBodyTextStyle"] };
        var dialog = new ContentDialog { Title = title, Content = content, CloseButtonText = "Close", XamlRoot = Root.XamlRoot };
        App.Themes.Attach(dialog); App.Accent.Attach(dialog); await dialog.ShowAsync();
    }
    private async void Help_Click(object sender, RoutedEventArgs e) => await ShowHelp("How to play", "Create a campaign from File. Select a character and an available action. Every accepted action saves immediately. Ask Keeper Sen for a key, enter the hall, unlock the stairs, recover the chart and return it. Training is optional.\n\nThe local DM is optional and requires a running local inference service. Enable it in Settings, describe an intent, then review and confirm the proposed action. Cancelling narration leaves the saved action intact.\n\nThis is the observatory development scenario, with fixed character statistics and limited combat rules.");
    private async void About_Click(object sender, RoutedEventArgs e) => await ShowHelp("About Journeyman", "Journeyman 0.2.0\nA Jupiter application by Ian Rastall.\n\nWinUI 3 interface, shared Jupiter.UI and an authoritative Rust campaign core. Original observatory development scenario. No rulebook text or model weights are bundled.");
    private void RestoreWindow() {
        var p = App.Preferences; var work = DisplayArea.GetFromWindowId(AppWindow.Id,DisplayAreaFallback.Nearest).WorkArea;
        var scale = GetDpiForWindow(WinRT.Interop.WindowNative.GetWindowHandle(this))/96.0;
        var width = Math.Clamp(p.X == int.MinValue ? (int)(1200*scale) : p.Width, Math.Min((int)(800*scale),work.Width),work.Width);
        var height = Math.Clamp(p.X == int.MinValue ? (int)(800*scale) : p.Height,Math.Min((int)(560*scale),work.Height),work.Height);
        var x = p.X == int.MinValue ? work.X+(work.Width-width)/2 : Math.Clamp(p.X,work.X,work.X+work.Width-width);
        var y = p.Y == int.MinValue ? work.Y+(work.Height-height)/2 : Math.Clamp(p.Y,work.Y,work.Y+work.Height-height);
        AppWindow.MoveAndResize(new RectInt32(x,y,width,height));
        if (AppWindow.Presenter is OverlappedPresenter presenter) { presenter.PreferredMinimumWidth = Math.Min((int)(800*scale),work.Width); presenter.PreferredMinimumHeight = Math.Min((int)(560*scale),work.Height); if (p.Maximized) presenter.Maximize(); }
    }
    private void SaveWindow() {
        var p = App.Preferences;
        if (AppWindow.Presenter is not OverlappedPresenter presenter || presenter.State == OverlappedPresenterState.Minimized) return;
        p.Maximized = presenter.State == OverlappedPresenterState.Maximized;
        if (!p.Maximized) { p.X=AppWindow.Position.X; p.Y=AppWindow.Position.Y; p.Width=AppWindow.Size.Width; p.Height=AppWindow.Size.Height; }
        try { p.Save(); } catch (Exception e) { App.Log(e); }
    }
    [LibraryImport("user32.dll")] private static partial uint GetDpiForWindow(nint hwnd);
}
