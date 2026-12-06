using System.IO;
using Microsoft.Win32;

namespace Darakseom.Windows;

public sealed class WindowsStartupRegistrationService
{
    private const string RunKeyPath =
        @"Software\Microsoft\Windows\CurrentVersion\Run";
    private const string ValueName = "Darakseom";
    private static readonly string[] PreviousValueNames = ["Another Surface", "Vellume"];
    private readonly string _runKeyPath;
    private readonly string? _executablePath;

    public WindowsStartupRegistrationService() : this(Environment.ProcessPath, RunKeyPath) { }

    internal WindowsStartupRegistrationService(string? executablePath, string runKeyPath)
    {
        _executablePath = executablePath;
        _runKeyPath = runKeyPath;
    }

    public bool IsEnabled()
    {
        using var key = Registry.CurrentUser.OpenSubKey(
            _runKeyPath,
            writable: false);
        return !string.IsNullOrWhiteSpace(key?.GetValue(ValueName) as string) ||
               PreviousValueNames.Any(name => !string.IsNullOrWhiteSpace(key?.GetValue(name) as string));
    }

    public void SetEnabled(bool enabled)
    {
        var executablePath = _executablePath;
        if (enabled && (string.IsNullOrWhiteSpace(executablePath) ||
                        !executablePath.EndsWith(".exe", StringComparison.OrdinalIgnoreCase) ||
                        !File.Exists(executablePath)))
        {
            throw new InvalidOperationException("자동 실행할 Darakseom 실행 파일을 찾지 못했습니다.");
        }
        using var key = Registry.CurrentUser.CreateSubKey(
            _runKeyPath,
            writable: true) ?? throw new InvalidOperationException(
            "Windows 자동 실행 레지스트리를 열 수 없습니다.");
        if (!enabled)
        {
            key.DeleteValue(ValueName, throwOnMissingValue: false);
        }
        else
        {
            var command = BuildCommand(executablePath!);
            key.SetValue(ValueName, command, RegistryValueKind.String);
            if (!string.Equals(key.GetValue(ValueName) as string, command, StringComparison.Ordinal))
                throw new IOException("Windows 자동 실행 등록을 확인하지 못했습니다.");
        }
        foreach (var name in PreviousValueNames) key.DeleteValue(name, throwOnMissingValue: false);
    }

    internal static string BuildCommand(string executablePath)
        => $"\"{Path.GetFullPath(executablePath)}\" --windows-startup";
}
