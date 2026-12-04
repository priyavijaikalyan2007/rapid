// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 6a39fb77-7fac-41a9-8034-41dfac56f1b6
// COMPONENT: Isolated mobile native test documents
// PURPOSE: Exercise actual file navigation without opening personal documents or reading data.
// FLOW: Explicit Debug test argument -> app-owned temporary examples -> native reader.
#if DEBUG
import Foundation

enum MobileReviewFixture
{
    private static let testID: UUID? = {
        let arguments = ProcessInfo.processInfo.arguments
        guard arguments.contains("--smoke-test") || arguments.contains("--demo")
        else
        {
            return nil
        }
        if let index = arguments.firstIndex(of: "--mobile-test-session"), arguments.indices.contains(index + 1),
           let id = UUID(uuidString: arguments[index + 1])
        {
            return id
        }
        return UUID()
    }()

    private static var root: URL?
    {
        testID.map
        {
            let base = ProcessInfo.processInfo.arguments.contains("--single-file-reference-test")
                ? URL.documentsDirectory : FileManager.default.temporaryDirectory
            return base.appendingPathComponent("monoleaf-mobile-tests-\($0.uuidString)")
        }
    }

    static var storageDirectory: URL?
    {
        root?.appendingPathComponent("ReadingData")
    }

    static var defaults: UserDefaults?
    {
        testID.flatMap
        {
            UserDefaults(suiteName: "us.outcrop.Monoleaf.tests.\($0.uuidString)")
        }
    }

    static func create() throws -> URL?
    {
        guard ProcessInfo.processInfo.arguments.contains("--smoke-test"),
              ProcessInfo.processInfo.arguments.contains("--mobile-ui-test"),
              let folder = root?.appendingPathComponent("Documents")
        else
        {
            return nil
        }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for (name, text) in [
            (
                "First.md",
                "# Mobile first document\n\nSelect this passage for a reading note.\n\n" +
                    "[Second](Second.md)\n\n[Linked section](Linked.md#linked-section)\n"
            ),
            ("Second.md", "# Mobile second document\n\nThe second tab has its own document.\n\n[Third](Third.md)\n"),
            ("Third.md", "# Mobile third document\n\nThe third tab also supports navigation.\n"),
            ("Rich.md", richSource),
            (
                "Paper.md",
                "# Paper layout example\n\n" + (1 ... 10).map
                {
                    "Paragraph \($0). " +
                        String(
                            repeating: "Synthetic text to compare the same paper layout on a phone and tablet. ",
                            count: 2
                        )
                        + "\n\n"
                }.joined()
            ),
            (
                "Welcome.md",
                "# Mobile reference example\n\nOpen [companion guide](Guide.md).\n\n" +
                    "With settings enabled: `Guide.md`.\n\n" + (1 ... 40).map
                    {
                        "Paragraph \($0). Synthetic reading text before the section.\n\n"
                    }.joined() +
                    "## 2. Tables and code\n\n| Item | Value |\n| --- | --- |\n| Local | Yes |\n\n" +
                    (1 ... 30).map
                    {
                        "Later paragraph \($0). Synthetic text after the table.\n\n"
                    }.joined() +
                    "## 5. Optional references\n\nJump back to §2.\n"
            ),
            ("Guide.md", "# Companion guide\n\nAn app-owned companion document.\n"),
            (
                "Scroll.md",
                "# Mobile scroll document\n\n" + (1 ... 100).map
                {
                    "## Section \($0)\n\n" + String(repeating: "Synthetic reading text. ", count: 20) + "\n\n"
                }.joined() + "## Final section\n\nEnd of synthetic document.\n"
            ),
            (
                "Linked.md",
                "# Linked document\n\n" + (1 ... 40).map
                {
                    "Paragraph \($0). Synthetic reading text before the destination.\n\n"
                }.joined() + "## Linked section\n\nLinked section target.\n"
            )
        ]
        {
            let file = folder.appendingPathComponent(name)
            if !FileManager.default.fileExists(atPath: file.path)
            {
                try Data(text.utf8).write(to: file)
            }
        }
        return folder
    }

    private static let richSource = """
        # Mobile rich content

        | Feature | Value |
        | --- | --- |
        | Local | Yes |

        ```csharp
        public bool IsReady(int count)
        {
            return count > 0;
        }
        ```

        $$
        E = mc^2
        $$

        ```mermaid
        flowchart LR
            A[Read] --> B[Take notes]
        ```
        """
}
#endif
