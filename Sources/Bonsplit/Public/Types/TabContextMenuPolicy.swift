/// Selects which family of actions Bonsplit exposes in a tab context menu.
public enum TabContextMenuPolicy: Sendable, Equatable {
    /// Exposes the complete Bonsplit context menu, including host destinations and browser utilities.
    case standard

    /// Keeps a curated action set scoped to the current workspace.
    ///
    /// This hides built-in tab creation, browser utilities, host move destinations, and identifiers.
    /// Pane movement remains available as direct actions, while conversation forks are limited to
    /// splits or a new tab in the current workspace.
    case workspaceFocused
}
