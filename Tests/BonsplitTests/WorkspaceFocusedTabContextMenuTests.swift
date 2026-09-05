import AppKit
import SwiftUI
import Testing
@testable import Bonsplit

@Suite("Workspace-focused tab context menus")
@MainActor
struct WorkspaceFocusedTabContextMenuTests {
    @Test
    func terminalMenuOmitsOutOfScopeActions() throws {
        let target = TabContextMenuActionTarget()
        let state = TabContextMenuState(
            isPinned: false,
            isUnread: false,
            isBrowser: false,
            isAudioMuted: false,
            isTerminal: true,
            hasCustomTitle: true,
            canCloseToLeft: true,
            canCloseToRight: true,
            canCloseOthers: true,
            canMoveToNewWorkspace: true,
            canMoveToLeftPane: false,
            canMoveToRightPane: true,
            canForkConversation: true,
            canUpdateClaude: true,
            canTerminateRemoteTmux: true,
            forkConversationDefaultAction: .forkConversationNewWorkspace,
            isZoomed: false,
            hasSplits: true,
            shortcuts: [:],
            policy: .workspaceFocused
        )
        var moveDestinationRequestCount = 0
        let snapshot = TabContextMenuSnapshot(
            tabId: UUID(),
            state: state,
            moveDestinationsProvider: {
                moveDestinationRequestCount += 1
                return [TabContextMoveDestination(id: "workspace:abc", title: "Workspace A")]
            }
        )

        let menu = TabContextMenuBuilder.makeMenu(snapshot: snapshot, target: target)
        #expect(moveDestinationRequestCount == 0)

        let topLevelActionIds = Set(menu.items.compactMap { $0.representedObject as? String })
        for action in [
            TabContextAction.rename, .clearName, .updateClaude, .moveToLeftPane,
            .moveToRightPane, .toggleZoom, .togglePin, .markAsUnread, .close,
        ] {
            #expect(topLevelActionIds.contains(action.rawValue))
        }
        let leftItem = try #require(contextMenuItem(for: .moveToLeftPane, in: menu))
        let rightItem = try #require(contextMenuItem(for: .moveToRightPane, in: menu))
        #expect(!leftItem.isEnabled)
        #expect(rightItem.isEnabled)

        let hiddenTopLevelActions: [TabContextAction] = [
            .newTerminalToRight, .newBrowserToRight, .move,
            .moveToNewWorkspace, .copyIdentifiers, .forkConversation,
        ]
        for action in hiddenTopLevelActions {
            #expect(!topLevelActionIds.contains(action.rawValue), "Unexpected action: \(action)")
        }

        let forkSubmenu = try #require(menu.items.compactMap(\.submenu).first)
        let forkDestinationItems = forkSubmenu.items.filter { !$0.isSeparatorItem }
        #expect(forkDestinationItems.compactMap { $0.representedObject as? String } == [
            TabContextAction.forkConversationRight.rawValue,
            TabContextAction.forkConversationLeft.rawValue,
            TabContextAction.forkConversationTop.rawValue,
            TabContextAction.forkConversationBottom.rawValue,
            TabContextAction.forkConversationNewTab.rawValue,
        ])
        #expect(forkDestinationItems.map(\.state) == [.on, .off, .off, .off, .off])
        #expect(!forkDestinationItems.contains(where: {
            $0.representedObject as? String == TabContextAction.forkConversationNewWorkspace.rawValue
        }))
        #expect(!zip(menu.items, menu.items.dropFirst()).contains(where: { pair in
            pair.0.isSeparatorItem && pair.1.isSeparatorItem
        }))

        let actionableItems = menu.items.filter { !$0.isSeparatorItem }
        #expect(actionableItems.last?.representedObject as? String == TabContextAction.terminateRemoteTmux.rawValue)
    }

    @Test
    func browserMenuOmitsBrowserUtilities() {
        let target = TabContextMenuActionTarget()
        let snapshot = TabContextMenuSnapshot(
            tabId: UUID(),
            state: TabContextMenuState(
                isPinned: false,
                isUnread: false,
                isBrowser: true,
                isAudioMuted: true,
                isTerminal: false,
                hasCustomTitle: false,
                canCloseToLeft: false,
                canCloseToRight: false,
                canCloseOthers: false,
                canMoveToNewWorkspace: true,
                canMoveToLeftPane: false,
                canMoveToRightPane: false,
                canForkConversation: false,
                canUpdateClaude: false,
                canTerminateRemoteTmux: false,
                forkConversationDefaultAction: .forkConversationRight,
                isZoomed: false,
                hasSplits: false,
                shortcuts: [:],
                policy: .workspaceFocused
            ),
            moveDestinationsProvider: { [] }
        )

        let menu = TabContextMenuBuilder.makeMenu(snapshot: snapshot, target: target)
        let actionIds = Set(menu.items.compactMap { $0.representedObject as? String })
        for action in [
            TabContextAction.newTerminalToRight, .newBrowserToRight, .toggleAudioMute,
            .reload, .duplicate, .move, .moveToNewWorkspace, .copyIdentifiers,
        ] {
            #expect(!actionIds.contains(action.rawValue), "Unexpected action: \(action)")
        }
        #expect(!menu.items.contains(where: { $0.submenu != nil }))
    }

    private func contextMenuItem(for action: TabContextAction, in menu: NSMenu) -> NSMenuItem? {
        menu.items.first { $0.representedObject as? String == action.rawValue }
    }
}
