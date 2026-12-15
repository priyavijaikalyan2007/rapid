// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: f46ba447-be4c-48ab-82eb-3a21e36d7512
// Created: 2026
// COMPONENT: Monoleaf mobile registration tests
// PURPOSE: Check what Files and the system share sheet can discover before launching Monoleaf.
// RELATES: Mobile/Info.plist, Share/Info.plist
// FLOW: Source property lists -> system registration contracts.
import Foundation
import Testing

struct MobileShareRegistrationTests
{
    private let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()

    private func plist(_ path: String) throws -> [String: Any]
    {
        let data = try Data(contentsOf: root.appendingPathComponent(path))
        let value = try PropertyListSerialization.propertyList(from: data, format: nil)
        return try #require(value as? [String: Any])
    }

    @Test func markdownIsADefaultCandidateSeparateFromPlainText() throws
    {
        let info = try plist("Mobile/Info.plist")
        let types = try #require(info["CFBundleDocumentTypes"] as? [[String: Any]])
        #expect(types.contains
        {
            $0["LSItemContentTypes"] as? [String] == ["net.daringfireball.markdown"] &&
                $0["LSHandlerRank"] as? String == "Default" && $0["CFBundleTypeRole"] as? String == "Viewer"
        })
    }

    @Test func appEmbedsShareExtension() throws
    {
        let project = try plist("Monoleaf.xcodeproj/project.pbxproj")
        let objects = try #require(project["objects"] as? [String: [String: Any]])
        let app = try #require(objects.values.first
        {
            $0["name"] as? String == "MonoleafMobile"
        })
        let phases = try #require(app["buildPhases"] as? [String])
        let copy = try #require(phases.compactMap
        {
            objects[$0]
        }.first
        {
            $0["dstSubfolderSpec"] as? String == "13"
        })
        let files = try #require(copy["files"] as? [String])
        let products = files.compactMap
        {
            objects[$0]?["fileRef"] as? String
        }
        #expect(products.contains
        {
            objects[$0]?["path"] as? String == "MonoleafShare.appex"
        })
    }

    @Test func shareAndReaderUseTheSameGroup() throws
    {
        for path in ["Mobile/Monoleaf.entitlements", "Share/MonoleafShare.entitlements"]
        {
            let settings = try plist(path)
            #expect(settings["com.apple.security.application-groups"] as? [String] == ["group.us.outcrop.MonoMark"])
        }
    }

    @Test func shareAcceptsBrowserLinksAndFiles() throws
    {
        let info = try plist("Share/Info.plist")
        let point = try #require(info["NSExtension"] as? [String: Any])
        #expect(point["NSExtensionPointIdentifier"] as? String == "com.apple.share-services")
        let attributes = try #require(point["NSExtensionAttributes"] as? [String: Any])
        let rule = try #require(attributes["NSExtensionActivationRule"] as? [String: Any])
        for key in ["NSExtensionActivationSupportsWebURLWithMaxCount", "NSExtensionActivationSupportsFileWithMaxCount"]
        {
            #expect(rule[key] as? Int == 1)
        }
    }
}
