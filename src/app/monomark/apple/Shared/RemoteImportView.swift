// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: f79a56ed-275a-4eb4-b7ca-7a23f7ec31b0
// COMPONENT: Explicit URL import form
// PURPOSE: Open a public Markdown source through the existing local document reader.
import SwiftUI

struct RemoteImportView: View
{
    @ObservedObject var session: ReaderSession
    @State private var input = ""
    @State private var problem: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View
    {
        VStack(alignment: .leading, spacing: 16)
        {
            Text("Open Markdown URL").font(.headline)
            TextField("HTTPS Markdown or GitHub file URL", text: $input)
                .textFieldStyle(.roundedBorder).autocorrectionDisabled()
                .accessibilityIdentifier("markdown-url-input")
            Text(
                """
                Public GitHub file links and raw Markdown URLs are supported. A local copy is downloaded, up to 16 \
                MiB.
                """
            )
            .font(.caption).foregroundStyle(.secondary)
            Text("Remote loading and Offline mode are controlled separately in Settings.")
                .font(.caption).foregroundStyle(.secondary)
            if let problem
            {
                Text(problem).foregroundStyle(.red)
            }
            HStack
            {
                Spacer()
                Button("Cancel")
                {
                    dismiss()
                }.keyboardShortcut(.cancelAction)
                Button("Open")
                {
                    do
                    {
                        let source = try RemoteMarkdownLocation.resolve(input)
                        session.beginRemoteImport(source.absoluteString)
                        dismiss()
                    }
                    catch
                    {
                        problem = error.localizedDescription
                    }
                }.keyboardShortcut(.defaultAction)
                .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }.padding(20)
        #if os(macOS)
        .frame(minWidth: 440, idealWidth: 520)
        #endif
    }
}
