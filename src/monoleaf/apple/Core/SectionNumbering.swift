// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 0fb78664-5622-4cb4-9961-37f35acb4a46
// COMPONENT: Reader section numbering
// PURPOSE: Share bounded level rules between the native preview and the offline renderer.
import Foundation

struct SectionLevel: Codable, Equatable, Sendable
{
    static let styles = ["1", "A", "a", "I", "i"]
    var style = "1"
    var parents = true
    var separator = "."
    var prefix = ""
    var suffix = ""

    mutating func normalize()
    {
        if !Self.styles.contains(style)
        {
            style = "1"
        }
        separator = Self.literal(separator, limit: 4)
        prefix = Self.literal(prefix, limit: 16)
        suffix = Self.literal(suffix, limit: 16)
    }

    static func literal(_ text: String, limit: Int) -> String
    {
        String(text.unicodeScalars.prefix(limit).filter
        {
            !CharacterSet.controlCharacters.contains($0)
        })
    }
}

/// The stored custom scheme survives a temporary switch to a preset.
struct SectionNumbering: Codable, Equatable, Sendable
{
    static let schemes = [
        "Decimal",
        "Alphabetic",
        "Roman",
        "Traditional outline",
        "Legal outline",
        "Mixed hierarchy",
        "Custom"
    ]
    static let count = 6
    var hide = false
    var detection = "standard"
    var patterns = ""
    var scheme = "Decimal"
    var inline = true
    var appendix = "A"
    var appendixPrefix = "Appendix "
    var custom = Array(repeating: SectionLevel(), count: count)

    mutating func normalize()
    {
        if !Self.schemes.contains(scheme)
        {
            scheme = "Decimal"
        }
        if !["standard", "conservative", "custom"].contains(detection)
        {
            detection = "standard"
        }
        if appendix != "off" && !SectionLevel.styles.contains(appendix)
        {
            appendix = "A"
        }
        appendixPrefix = SectionLevel.literal(appendixPrefix, limit: 16)
        patterns = String(patterns.unicodeScalars.prefix(512))
        custom = (0 ..< Self.count).map
        { index in
            var rule = custom.indices.contains(index) ? custom[index] : SectionLevel()
            rule.normalize()
            return rule
        }
    }

    var levels: [SectionLevel]
    {
        switch scheme
        {
        case "Alphabetic": return Self.rules("A11111")
        case "Roman": return Self.rules("I11111")
        case "Traditional outline": return Self.rules("IA1ai1", standalone: true)
        case "Legal outline": return Self.rules("1aiA1i", standalone: true, legal: true)
        case "Mixed hierarchy": return Self.rules("AI1ai1")
        case "Custom": return custom
        default: return Self.rules("111111")
        }
    }

    private static func rules(_ styles: String, standalone: Bool = false, legal: Bool = false) -> [SectionLevel]
    {
        styles.enumerated().map
        { index, style in
            let wrapped = legal && index > 0
            return SectionLevel(
                style: String(style),
                parents: !standalone,
                prefix: wrapped ? "(" : "",
                suffix: wrapped ? ")" : standalone ? "." : ""
            )
        }
    }

    /// Each style key is its first counter. Only decimal gutter labels include the section sign.
    var samples: [String]
    {
        let rules = levels
        let sign = !inline && scheme == "Decimal" ? "§ " : ""
        return rules.enumerated().map
        { index, rule in
            let parts = rule.parents ? rules.prefix(index + 1).map(\.style) : [rule.style]
            return sign + rule.prefix + parts.joined(separator: rule.separator) + rule.suffix
        }
    }

    var hasInvalidPatterns: Bool
    {
        patterns.split(separator: "\n").contains
        {
            $0.components(separatedBy: "{n}").count != 2
        }
    }
}
