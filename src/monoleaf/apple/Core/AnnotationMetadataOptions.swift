// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: ba4144f3-aa85-4d01-91c8-a4b7445f0b44
// COMPONENT: Optional annotation metadata presentation
// PURPOSE: Select display/export fields independently of persistent annotation identity.
import Foundation

struct AnnotationMetadataOptions: Codable, Equatable, Sendable
{
    var timestamps = false
    var identities = false

    func fields(for annotation: ReadingAnnotation, localizedDates: Bool = false) -> [AnnotationMetadataField]
    {
        var fields: [AnnotationMetadataField] = []
        let changed = (annotation.updatedAt ?? annotation.createdAt) > annotation.createdAt + 1 ||
            annotation.updatedIdentity != annotation.createdIdentity
        if timestamps
        {
            if let date = date(annotation.createdAt, localized: localizedDates)
            {
                fields.append(AnnotationMetadataField(label: "Created", value: date))
            }
            if changed, let date = date(annotation.updatedAt, localized: localizedDates)
            {
                fields.append(AnnotationMetadataField(label: "Updated", value: date))
            }
        }
        if identities
        {
            fields += identityFields(annotation.createdIdentity, prefix: "Created")
            if changed
            {
                fields += identityFields(annotation.updatedIdentity, prefix: "Updated")
            }
        }
        return fields
    }

    private func identityFields(_ identity: AnnotationIdentity?, prefix: String) -> [AnnotationMetadataField]
    {
        guard let identity
        else
        {
            return []
        }
        var fields: [AnnotationMetadataField] = []
        if !identity.author.isEmpty
        {
            fields.append(AnnotationMetadataField(
                label: prefix + " by",
                value: identity.author
            ))
        }
        if !identity.device.isEmpty
        {
            fields.append(AnnotationMetadataField(
                label: prefix + " on",
                value: identity.device
            ))
        }
        return fields
    }

    private func date(_ seconds: Double?, localized: Bool) -> String?
    {
        guard let seconds, seconds.isFinite, (-62135596800 ... 253402300799).contains(seconds)
        else
        {
            return nil
        }
        let value = Date(timeIntervalSince1970: seconds)
        return localized ? value.formatted(date: .abbreviated, time: .shortened) : value.formatted(.iso8601)
    }
}

extension AnnotationMetadataOptions
{
    private enum CodingKeys: String, CodingKey
    {
        case timestamps, identities
    }

    init(from decoder: Decoder) throws
    {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        timestamps = try values.decodeIfPresent(Bool.self, forKey: .timestamps) ?? false
        identities = try values.decodeIfPresent(Bool.self, forKey: .identities) ?? false
    }
}
