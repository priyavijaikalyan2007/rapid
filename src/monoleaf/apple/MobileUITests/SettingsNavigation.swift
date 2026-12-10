// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 17c487ae-e7fb-4c1e-9b23-63f9d75b1f78
// COMPONENT: Native Settings test navigation
// PURPOSE: Select real category links in both split and collapsed native navigation.
import XCTest

@MainActor
enum SettingsNavigation
{
    static func select(_ title: String, in app: XCUIApplication)
    {
        let category = app.buttons["settings-category-" + title]
        if !category.waitForExistence(timeout: 3) || !category.isHittable
        {
            let back = app.navigationBars.buttons["Settings"]
            XCTAssertTrue(back.waitForExistence(timeout: 5))
            back.tap()
        }
        XCTAssertTrue(category.waitForExistence(timeout: 5))
        category.tap()
    }
}
