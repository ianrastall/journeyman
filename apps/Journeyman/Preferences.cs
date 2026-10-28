using System.Text.Json;
namespace Journeyman;
public sealed class Preferences : Jupiter.UI.IAccentPreferences, Jupiter.UI.IThemePreferences
{
    public static string DirectoryPath => Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Jupiter", "Journeyman");
    public string? Theme { get; set; }
    public bool UseCustomAccent { get; set; }
    public string? CustomAccent { get; set; }
    public string LastCampaign { get; set; } = "";
    public bool UseLocalDm { get; set; }
    public string Endpoint { get; set; } = "http://127.0.0.1:18081/v1/chat/completions";
    public string Model { get; set; } = "journeyman-dm";
    public int X { get; set; } = int.MinValue;
    public int Y { get; set; } = int.MinValue;
    public int Width { get; set; } = 1200;
    public int Height { get; set; } = 800;
    public bool Maximized { get; set; }
    private static string FilePath => Path.Combine(DirectoryPath, "settings.json");
    public static Preferences Load() {
        try { return File.Exists(FilePath) ? JsonSerializer.Deserialize<Preferences>(File.ReadAllText(FilePath)) ?? new() : new(); }
        catch (Exception e) when(e is IOException or UnauthorizedAccessException or JsonException) { return new(); }
    }
    public void Save() {
        Directory.CreateDirectory(DirectoryPath);
        File.WriteAllText(FilePath+".tmp", JsonSerializer.Serialize(this)); File.Move(FilePath+".tmp",FilePath,true);
    }
}
