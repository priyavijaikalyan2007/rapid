// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: aa402c82-64b4-4051-803f-6485f6e25967
// Created: 2026
// COMPONENT: Bounded reading-location navigation
// PURPOSE: Unify heading jumps and document changes while retaining positions and access references.
import Foundation

struct ReadingNavigationHistory
{
    private var entries: [ReadingState] = []
    private(set) var index = -1
    private let capacity: Int
    var count: Int
    {
        entries.count
    }

    var canGoBack: Bool
    {
        index > 0
    }

    var canGoForward: Bool
    {
        entries.indices.contains(index + 1)
    }

    init(capacity: Int = 256)
    {
        self.capacity = min(512, max(2, capacity))
    }

    mutating func record(_ target: ReadingState, from origin: ReadingState? = nil)
    {
        if let origin
        {
            updateCurrent(origin)
        }
        if entries.indices.contains(index), Self.sameLocation(entries[index], target)
        {
            entries[index] = target
            return
        }
        entries = Array(entries.prefix(index + 1)) + [target]
        if entries.count > capacity
        {
            entries.removeFirst(entries.count - capacity)
        }
        index = entries.count - 1
    }

    mutating func updateCurrent(_ state: ReadingState)
    {
        guard entries.indices.contains(index), Self.sameDocument(entries[index], state)
        else
        {
            return
        }
        entries[index] = state
    }

    mutating func move(_ direction: Int, from current: ReadingState) -> ReadingState?
    {
        guard [-1, 1].contains(direction), entries.indices.contains(index + direction)
        else
        {
            return nil
        }
        updateCurrent(current)
        index += direction
        return entries[index]
    }

    static func sameDocument(_ first: ReadingState, _ second: ReadingState) -> Bool
    {
        (!first.id.isEmpty && first.id == second.id) ||
            URL(fileURLWithPath: first.path).standardizedFileURL == URL(fileURLWithPath: second.path)
            .standardizedFileURL
    }

    private static func sameLocation(_ first: ReadingState, _ second: ReadingState) -> Bool
    {
        sameDocument(first, second) && first.anchor == second.anchor &&
            abs(first.offset - second.offset) < 0.5 && abs(first.zoom - second.zoom) < 0.001
    }
}
