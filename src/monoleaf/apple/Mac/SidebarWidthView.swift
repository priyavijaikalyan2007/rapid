// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: e434c94a-e1a2-4fc5-8547-f8bcae82ee34
// Created: 2026
// COMPONENT: Native split-view width observation
// PURPOSE: Separate user divider widths from automatic resizing and collapse.
import AppKit

@MainActor final class SidebarWidthView: NSView
{
    weak var session: ReaderSession?
    var leading = true
    private weak var observedSplit: NSSplitView?
    private var restoreSerial = 0
    private var applying = false
    private var lastRestore = ""

    override init(frame frameRect: NSRect)
    {
        super.init(frame: frameRect)
        setAccessibilityElement(false)
    }

    convenience init()
    {
        self.init(frame: .zero)
    }

    deinit
    {
        NotificationCenter.default.removeObserver(self)
    }

    required init?(coder: NSCoder)
    {
        nil
    }

    override func viewDidMoveToWindow()
    {
        super.viewDidMoveToWindow()
        if window == nil
        {
            lastRestore = ""
        }
        scheduleRestore()
    }

    override func hitTest(_ point: NSPoint) -> NSView?
    {
        nil
    }

    override func layout()
    {
        super.layout()
        scheduleRestore()
    }

    func nativePane() -> (split: NSSplitView, index: Int)?
    {
        var ancestor = superview
        while let view = ancestor
        {
            if let split = view as? NSSplitView, split.isVertical,
               let index = split.arrangedSubviews.firstIndex(where: {
                   self.isDescendant(of: $0)
               })
            {
                return (split, index)
            }
            ancestor = view.superview
        }
        return nil
    }

    func scheduleRestore()
    {
        guard window != nil
        else
        {
            return
        }
        restoreSerial &+= 1
        let serial = restoreSerial
        // Wait for native presentation/layout animation to settle before applying a preferred divider.
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(80))
        { [weak self] in
            guard let self, restoreSerial == serial
            else
            {
                return
            }
            restoreWidth()
        }
    }

    private func restoreWidth()
    {
        guard let session, let pane = nativePane(), pane.split.arrangedSubviews.count > 1
        else
        {
            return
        }
        observe(pane.split)
        let sizing = session.sidebarSizing
        let width = leading ? sizing.leftWidth : sizing.rightWidth
        let visible = leading ? session.showSidebar : session.annotations.shown
        let token = "\(session.documentEpoch)|\(width)|\(session.sidebarAvailableWidth)|\(visible)|\(pane.split.bounds.width)"
        if !visible
        {
            lastRestore = ""
        }
        guard visible, token != lastRestore
        else
        {
            return
        }
        let frame = pane.split.arrangedSubviews[pane.index].frame
        guard frame.width > 0, !pane.split.isSubviewCollapsed(pane.split.arrangedSubviews[pane.index])
        else
        {
            return
        }
        lastRestore = token
        guard abs(frame.width - width) > 0.5
        else
        {
            return
        }
        let divider = leading ? pane.index : pane.index - 1
        guard divider >= 0, divider < pane.split.arrangedSubviews.count - 1
        else
        {
            return
        }
        applying = true
        defer { applying = false }
        let position = leading ? frame.minX + width : frame.maxX - width
        pane.split.setPosition(position, ofDividerAt: divider)
    }

    private func observe(_ split: NSSplitView)
    {
        guard observedSplit !== split
        else
        {
            return
        }
        NotificationCenter.default.removeObserver(self, name: NSSplitView.didResizeSubviewsNotification, object: nil)
        observedSplit = split
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(splitResized(_:)),
            name: NSSplitView.didResizeSubviewsNotification,
            object: split
        )
    }

    @objc func splitResized(_ notification: Notification)
    {
        guard !applying, let pane = nativePane(), notification.object as? NSSplitView === pane.split
        else
        {
            return
        }
        let user = (notification.userInfo?["NSSplitViewUserResizeKey"] as? NSNumber)?.boolValue == true
        let divider = (notification.userInfo?["NSSplitViewDividerIndex"] as? NSNumber)?.intValue
        if user, divider == (leading ? pane.index : pane.index - 1)
        {
            session?.recordSidebarWidth(pane.split.arrangedSubviews[pane.index].frame.width, leading: leading)
        }
        else
        {
            scheduleRestore()
        }
    }
}
