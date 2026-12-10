// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: e3bd74db-63fe-4484-ae25-202039510f12
// COMPONENT: Native product information
// PURPOSE: Show copyable version, build, copyright, license, and privacy details.
import SwiftUI

struct ReaderAboutView: View
{
    var showsDone = true
    @Environment(\.dismiss) private var dismiss
    var body: some View
    {
        Form
        {
            ReaderAboutContent()
        }
        .formStyle(.grouped)
        .safeAreaInset(edge: .bottom)
        {
            if showsDone
            {
                HStack
                {
                    Spacer()
                    Button("Done")
                    {
                        dismiss()
                    }
                }.padding(12)
            }
        }
        .frame(minWidth: 320, idealWidth: 480)
    }
}
