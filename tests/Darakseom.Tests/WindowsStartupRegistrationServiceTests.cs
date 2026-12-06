using Darakseom.Windows;

namespace Darakseom.Tests;

public sealed class WindowsStartupRegistrationServiceTests
{
    [Fact]
    public void BuildCommand_QuotesExecutableAndUsesBackgroundStartupArgument()
    {
        var command = WindowsStartupRegistrationService.BuildCommand(
            @"C:\Program Files\Darakseom\Darakseom.exe");

        Assert.Equal(
            "\"C:\\Program Files\\Darakseom\\Darakseom.exe\" --windows-startup",
            command);
    }

    [Theory]
    [InlineData("Another Surface")]
    [InlineData("Vellume")]
    public void EnableAndDisable_UpdatesOnlyOurRegistrationAndRemovesLegacyName(string previousName)
    {
        var path = @"Software\Darakseom.Tests\Startup-" + Guid.NewGuid().ToString("N");
        try
        {
            using (var key = Microsoft.Win32.Registry.CurrentUser.CreateSubKey(path))
            {
                key.SetValue(previousName, "old path");
                key.SetValue("OtherApp", "untouched");
            }
            var service = new WindowsStartupRegistrationService(Environment.ProcessPath, path);
            Assert.True(service.IsEnabled());
            service.SetEnabled(true);
            Assert.True(service.IsEnabled());
            using (var key = Microsoft.Win32.Registry.CurrentUser.OpenSubKey(path)!)
            {
                Assert.Null(key.GetValue(previousName));
                Assert.Equal("untouched", key.GetValue("OtherApp"));
                Assert.Equal(WindowsStartupRegistrationService.BuildCommand(Environment.ProcessPath!), key.GetValue("Darakseom"));
            }
            service.SetEnabled(false);
            Assert.False(service.IsEnabled());
            using var after = Microsoft.Win32.Registry.CurrentUser.OpenSubKey(path)!;
            Assert.Equal("untouched", after.GetValue("OtherApp"));
        }
        finally { Microsoft.Win32.Registry.CurrentUser.DeleteSubKeyTree(path, throwOnMissingSubKey: false); }
    }

    [Fact]
    public void Enable_RejectsMissingExecutableBeforeWritingRegistration()
    {
        var path = @"Software\Darakseom.Tests\Startup-" + Guid.NewGuid().ToString("N");
        var service = new WindowsStartupRegistrationService(@"Z:\Missing\Darakseom.exe", path);
        Assert.Throws<InvalidOperationException>(() => service.SetEnabled(true));
        using var key = Microsoft.Win32.Registry.CurrentUser.OpenSubKey(path);
        Assert.Null(key);
    }
}
