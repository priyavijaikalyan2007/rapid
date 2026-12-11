// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: e9234e7b-878a-496c-adcc-4f41afec135f
// COMPONENT: Configurable local annotation metadata
// PURPOSE: Show saved timestamps and opt-in attribution without inferring past author identities.
import SwiftUI

struct AnnotationMetadataView: View
{
    let annotation: ReadingAnnotation
    @ObservedObject var settings: AnnotationAttributionSettings

    var body: some View
    {
        let options = AnnotationMetadataOptions(
            timestamps: settings.policy.showTimestamps,
            identities: settings.policy.showIdentity
        )
        VStack(alignment: .leading, spacing: 2)
        {
            ForEach(options.fields(for: annotation, localizedDates: true))
            {
                Text($0.label + ": " + $0.value).textSelection(.enabled)
            }
        }.font(.caption2).foregroundStyle(.secondary)
    }
}
