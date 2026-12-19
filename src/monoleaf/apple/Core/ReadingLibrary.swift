// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 4fbd30ff-921c-4708-ab29-544f155a3330
// COMPONENT: Observable saved-reading metadata
// PURPOSE: Refresh bounded library pages and batch visible file badges after durable local changes.
import Foundation
import Combine

@MainActor
final class ReadingLibrary: ObservableObject
{
    @Published var query = ""
    @Published var filter: ReadingDataFilter = .all
    @Published private(set) var files: [ReadingDataSummary] = []
    @Published private(set) var workspaces: [WorkspaceReadingSummary] = []
    @Published private(set) var badges: [String: ReadingDataSummary] = [:]
    @Published private(set) var moreFiles = false
    @Published private(set) var moreWorkspaces = false
    @Published private(set) var loading = false
    @Published private(set) var error: String?
    private let store: AnnotationStore?
    private let workspaceLibrary: WorkspaceLibrary
    private var changes: AnyCancellable?
    private var visiblePaths: Set<String> = []
    private var workspaceOffset = 0
    private var ticket = UUID()
    private var badgeTicket = UUID()
    private var active = false
    private var workspacePath: String?

    private var loaded = false
    var canShowEmptyState: Bool
    {
        loaded && !loading && error == nil
    }

    var canRetry: Bool
    {
        store != nil
    }

    init(store: AnnotationStore?, workspaces: WorkspaceLibrary, startupError: String? = nil)
    {
        self.store = store
        workspaceLibrary = workspaces
        // A missing store cannot recover through another query. Preserve the startup diagnosis.
        guard store != nil
        else
        {
            error = startupError ?? "Saved reading data is unavailable. Reopen Monoleaf to try again."
            return
        }
        changes = NotificationCenter.default.publisher(for: AnnotationStore.dataChanged)
            .receive(on: RunLoop.main)
            .filter
            {
                ($0.object as? String) == store?.storagePath
            }
            .debounce(for: .milliseconds(100), scheduler: RunLoop.main)
            .sink
            { [weak self] _ in
                Task
                { @MainActor [weak self] in
                    guard let self
                    else
                    {
                        return
                    }
                    await refreshBadges()
                    if active
                    {
                        await refresh()
                    }
                }
            }
    }

    func refresh(append: Bool = false) async
    {
        active = true
        guard let store
        else
        {
            return
        }
        ticket = UUID()
        let request = ticket
        let query = query
        let filter = filter
        let fileOffset = append ? files.count : 0
        let rootOffset = append ? workspaceOffset : 0
        let needsRoots = !append || moreWorkspaces
        loading = true
        do
        {
            async let page = store.summaries(query: query, filter: filter, limit: 100, offset: fileOffset)
            async let roots = needsRoots ? workspaceLibrary.readingPage(using: store, query: query, offset: rootOffset)
                : WorkspaceReadingPage(records: [], nextOffset: nil)
            let (filePage, workspacePage) = try await (page, roots)
            guard request == ticket, query == self.query, filter == self.filter
            else
            {
                return
            }
            files = append ? files + filePage : filePage
            workspaces = append ? workspaces + workspacePage.records : workspacePage.records
            moreFiles = filePage.count == 100
            moreWorkspaces = workspacePage.nextOffset != nil
            workspaceOffset = workspacePage.nextOffset ?? rootOffset
            loaded = true
            loading = false
            error = nil
        }
        catch
        {
            guard request == ticket, query == self.query, filter == self.filter
            else
            {
                return
            }
            self.error = error.localizedDescription
            loading = false
        }
    }

    func deactivate()
    {
        active = false
        ticket = UUID()
        loading = false
    }

    func resetVisibleFiles()
    {
        badgeTicket = UUID()
        visiblePaths = []
        badges = [:]
    }

    func observeWorkspace(_ folder: URL, files: [String]) async
    {
        let path = folder.standardizedFileURL.path
        if workspacePath != path
        {
            resetVisibleFiles()
            workspacePath = path
        }
        await observeFiles(files)
    }

    func observeFiles(_ paths: [String]) async
    {
        visiblePaths.formUnion(paths.map
        {
            URL(fileURLWithPath: $0).standardizedFileURL.path
        })
        await refreshBadges()
    }

    func refreshBadges() async
    {
        guard let store
        else
        {
            return
        }
        badgeTicket = UUID()
        let request = badgeTicket
        do
        {
            let values = try await store.summaries(paths: Array(visiblePaths))
            guard request == badgeTicket
            else
            {
                return
            }
            badges = Dictionary(uniqueKeysWithValues: values.map
            {
                ($0.path, $0)
            })
        }
        catch
        {
            self.error = error.localizedDescription
        }
    }
}
