namespace Darakseom.Core;

public sealed class AppPaths
{
    public AppPaths(string? rootDirectory = null)
    {
        RootDirectory = rootDirectory ?? ResolveDefaultRoot(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData));
    }

    public static string ResolveDefaultRoot(string localApplicationData)
    {
        // Keep absolute library paths and recovery markers valid on upgrades.
        var current = Path.Combine(localApplicationData, "Darakseom");
        if (File.Exists(Path.Combine(current, "settings.json"))) return current;
        // Version 1.1.1 preferred Vellume when both previous folders existed.
        foreach (var previousName in new[] { "Vellume", "Another Surface" })
        {
            var previous = Path.Combine(localApplicationData, previousName);
            if (Directory.Exists(previous)) return previous;
        }
        return current;
    }

    public string RootDirectory { get; }
    public string SettingsFile => Path.Combine(RootDirectory, "settings.json");
    public string LibraryDirectory => Path.Combine(RootDirectory, "Library");
    public string LogDirectory => Path.Combine(RootDirectory, "Logs");
    public string LogFile => Path.Combine(LogDirectory, "darakseom.log");
    public string RenderDataDirectory => Path.Combine(RootDirectory, "Renderer");
    public string SessionMarkerFile => Path.Combine(
        RootDirectory,
        "session.active");

    public void EnsureCreated()
    {
        Directory.CreateDirectory(RootDirectory);
        Directory.CreateDirectory(LibraryDirectory);
        Directory.CreateDirectory(LogDirectory);
        Directory.CreateDirectory(RenderDataDirectory);
    }
}
