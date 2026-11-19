import AppKit

/// What a host needs to draw a tab's icon itself instead of Bonsplit's default.
///
/// Bonsplit hands one of these to ``BonsplitController/tabIconViewProvider`` for every tab it
/// lays out. The host returns a view to take over the icon slot, or `nil` to keep the default
/// (the favicon, the SF Symbol named by ``icon``, or the loading spinner).
public struct TabIconRequest {
    /// The tab the icon belongs to.
    public let tabId: TabID
    /// The tab's icon string, exactly as the host set it. Hosts may use their own scheme here.
    public let icon: String?
    /// Whether the tab is marked as loading.
    public let isLoading: Bool
    /// The side of the square icon slot, in points. A view may draw slightly outside it.
    public let size: CGFloat
    /// The colour Bonsplit would tint the default icon with.
    public let tint: NSColor
    /// Whether the tab is the selected one in its pane.
    public let isSelected: Bool

    /// Creates a request.
    ///
    /// - Parameters:
    ///   - tabId: The tab the icon belongs to.
    ///   - icon: The tab's icon string.
    ///   - isLoading: Whether the tab is marked as loading.
    ///   - size: The side of the icon slot, in points.
    ///   - tint: The default icon tint.
    ///   - isSelected: Whether the tab is selected in its pane.
    public init(tabId: TabID, icon: String?, isLoading: Bool, size: CGFloat, tint: NSColor, isSelected: Bool) {
        self.tabId = tabId
        self.icon = icon
        self.isLoading = isLoading
        self.size = size
        self.tint = tint
        self.isSelected = isSelected
    }
}
