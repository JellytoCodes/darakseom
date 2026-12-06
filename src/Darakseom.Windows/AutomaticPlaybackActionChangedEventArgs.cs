using Darakseom.Core;

namespace Darakseom.Windows;

internal sealed class AutomaticPlaybackActionChangedEventArgs(
    ApplicationPlaybackAction action) : EventArgs
{
    public ApplicationPlaybackAction Action { get; } = action;
}
