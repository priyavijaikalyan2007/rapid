// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 558ec362-9018-44af-8cb4-16eaaf67cdee
// COMPONENT: Optional local annotation attribution contracts
// PURPOSE: Preserve old records and immutable creation identity without automatic account inspection.
import Foundation
import Testing
@testable import MonoleafCore

@MainActor
struct AnnotationAttributionTests
{
    private func anchor() -> TextAnchor
    {
        TextAnchor(blockID: "b", quote: "Exact **source**", prefix: "", suffix: "", start: 0)
    }

    @Test func oldAnnotationPayloadNeedsNoIdentityFields() throws
    {
        let original = ReadingAnnotation(anchors: [anchor()])
        let restored = try JSONDecoder().decode(ReadingAnnotation.self, from: JSONEncoder().encode(original))
        #expect(restored.createdIdentity == nil)
        #expect(restored.updatedIdentity == nil)
        #expect(restored.createdAt == original.createdAt)
        #expect(restored.anchors == original.anchors)
    }

    @Test func identityCaptureIsExplicitAndLabelsAreBounded() throws
    {
        var policy = AnnotationAttributionPolicy()
        policy.author = "Alice"
        policy.device = "Review Mac"
        #expect(policy.identity == nil)
        policy.captureIdentity = true
        #expect(policy.identity == AnnotationIdentity(author: "Alice", device: "Review Mac"))
        policy.author = "  Alice\nWriter  "
        policy.device = String(repeating: "x", count: 500)
        policy.normalize()
        #expect(!policy.author.contains("\n"))
        #expect(policy.device.count <= 128)
        #expect(try JSONDecoder().decode(
            AnnotationAttributionPolicy.self,
            from: JSONEncoder().encode(policy)
        ) == policy)
    }

    @Test func settingsPersistWithoutChangingDocumentPreferences() async throws
    {
        let name = "monoleaf-attribution-test-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let settings = AnnotationAttributionSettings(defaults: defaults)
        settings.policy.captureIdentity = true
        settings.policy.author = "Reader"
        settings.policy.showTimestamps = false
        let reopened = AnnotationAttributionSettings(defaults: defaults)
        #expect(reopened.policy.author == "Reader")
        #expect(reopened.policy.captureIdentity)
        #expect(!reopened.policy.showTimestamps)
        #expect(defaults.data(forKey: "reader-defaults") == nil)
    }

    @Test func editingLabelsWhileCaptureIsOffPreservesSpacesAcrossReloads() async throws
    {
        let name = "monoleaf-attribution-draft-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let settings = AnnotationAttributionSettings(defaults: defaults)
        settings.policy.author = "Alice "
        settings.policy.device = "Review "
        try await Task.sleep(for: .milliseconds(30))
        #expect(settings.policy.author == "Alice ")
        #expect(settings.policy.device == "Review ")
        settings.policy.author += "Reader"
        settings.policy.device += "Mac"
        try await Task.sleep(for: .milliseconds(30))
        let reopened = AnnotationAttributionSettings(defaults: defaults)
        #expect(reopened.policy.author == "Alice Reader")
        #expect(reopened.policy.device == "Review Mac")
        #expect(reopened.policy.identity == nil)
        reopened.policy.captureIdentity = true
        #expect(reopened.policy.identity == AnnotationIdentity(author: "Alice Reader", device: "Review Mac"))
    }

    @Test func recordedLabelsTrimDraftPaddingAndIgnoreWhitespaceOnlyLabels()
    {
        var policy = AnnotationAttributionPolicy()
        policy.captureIdentity = true
        policy.author = "   "
        policy.device = " "
        #expect(policy.identity == nil)
        policy.author = " Alice Reader "
        policy.device = " Review Mac "
        #expect(policy.identity == AnnotationIdentity(author: "Alice Reader", device: "Review Mac"))
    }

    @Test func changingCommentsRetainsCreationMetadataAndRecordsTheCurrentEditor() async throws
    {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("annotations.sqlite")
        let model = AnnotationController(databaseURL: url)
        model.identityProvider = {
            AnnotationIdentity(author: "Alice", device: "Desk")
        }
        model.open(document: "one", path: "/book.md")
        await model.waitForLoad()
        model.selection = [anchor()]
        model.addSelection()
        #expect(await model.drain())
        let created = try #require(model.records.first)
        model.identityProvider = {
            AnnotationIdentity(author: "Bob", device: "Tablet")
        }
        var edited = created
        edited.comment = "A multiline\ncomment"
        edited.createdAt = 1
        edited.createdIdentity = nil
        model.update(edited)
        #expect(await model.drain())
        let saved = try await AnnotationStore(url: url).load(document: "one", path: "/book.md")
        #expect(saved.annotations[0].createdAt == created.createdAt)
        #expect(saved.annotations[0].createdIdentity?.author == "Alice")
        #expect(saved.annotations[0].updatedIdentity?.author == "Bob")
        #expect(saved.annotations[0].comment == edited.comment)
    }

    @Test func attributionExportIsExplicitAndEscapesEnteredLabels() throws
    {
        var mark = ReadingAnnotation(anchors: [anchor()])
        mark.createdAt = 0
        mark.createdIdentity = AnnotationIdentity(author: "Alice <reader>", device: "Review Mac")
        let ordinary = AnnotationExporter.annotationLines(mark, index: 0).joined(separator: "\n")
        #expect(!ordinary.contains("Alice"))
        let selected = AnnotationExporter.annotationLines(
            mark,
            index: 0,
            metadata: AnnotationMetadataOptions(timestamps: true, identities: true)
        ).joined(separator: "\n")
        #expect(selected.contains("1970\\-01\\-01"))
        #expect(selected.contains("Alice \\<reader\\>"))
        #expect(selected.contains("Review Mac"))
    }
}
