// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: e835f292-1b19-4e2b-b17a-7be21c2baf58
// Created: 2026
// COMPONENT: Export choice recovery
// PURPOSE: Keep content, layout and destination independent of cleanup and actual file authorization.
import Foundation
import Testing
@testable import MonoleafCore

struct ExportChoicePersistenceTests
{
    @Test func exportChoicesSurvivePreferencesAndAppDefaults() throws
    {
        let data = Data(
            #"{"exportOptions":{"includeAnnotations":false,"includeNotes":true,"layout":"inline","metadata":{"timestamps":true,"identities":true}},"exportDestination":"currentFile","exportCleanup":"ask"}"#
                .utf8
        )
        let value = try JSONDecoder().decode(ReaderPreferences.self, from: data)
        let name = "Monoleaf-export-choice-tests-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        try value.store(in: defaults)
        let restored = ReaderPreferences.forDocument(saved: nil, defaultsData: defaults.data(forKey: "reader-defaults"))
        let json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(restored)) as? [String: Any])
        let options = try #require(json["exportOptions"] as? [String: Any])
        #expect(options["includeAnnotations"] as? Bool == false)
        #expect(options["layout"] as? String == "inline")
        #expect(json["exportDestination"] as? String == "currentFile")
        #expect(restored.exportCleanup == .ask)
    }

    @Test func legacyAndPartialExportChoicesKeepDefaults() throws
    {
        let value = try JSONDecoder().decode(ReaderPreferences.self, from: Data("{}".utf8))
        let json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(value)) as? [String: Any])
        #expect(json["exportDestination"] as? String == "readingDataFile")
        let options = try #require(json["exportOptions"] as? [String: Any])
        #expect(options["includeAnnotations"] as? Bool == true)
        #expect(options["includeNotes"] as? Bool == true)
    }

    @Test func partialChoicesAndFutureEnumsDoNotResetOtherPreferences() throws
    {
        let data = Data(
            #"{"bodySize":22,"exportOptions":{"layout":"future","metadata":{"timestamps":true}},"exportDestination":"future"}"#
                .utf8
        )
        let value = try JSONDecoder().decode(ReaderPreferences.self, from: data)
        #expect(value.bodySize == 22)
        #expect(value.exportOptions.layout == .endSection)
        #expect(value.exportOptions.metadata == .init(timestamps: true, identities: false))
        #expect(value.exportDestination == .readingDataFile)
    }

    @Test func destinationFlagStaysDerivedAndMobileNeverRestoresCurrentFileWriteBack() throws
    {
        let selected = ReadingExportOptions(dataOnly: true)
        let restored = try JSONDecoder().decode(ReadingExportOptions.self, from: JSONEncoder().encode(selected))
        #expect(restored.dataOnly == false)
        #expect(ReadingExportDestination.currentFile.available(isMac: false) == .documentCopy)
        #expect(ReadingExportDestination.currentFile.available(isMac: true) == .currentFile)
        #expect(ReadingExportDestination.readingDataFile.available(isMac: false) == .readingDataFile)
    }
}
