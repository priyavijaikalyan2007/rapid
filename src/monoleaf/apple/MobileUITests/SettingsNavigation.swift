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
            if back.exists, back.isHittable
            {
                back.tap()
            }
            else
            {
                revealCategory(category, in: app)
            }
        }
        XCTAssertTrue(category.waitForExistence(timeout: 5))
        category.tap()
    }

    /// Scroll the detail column and keep the target clear of the fixed Done footer.
    static func reveal(_ element: XCUIElement, in app: XCUIApplication)
    {
        for _ in 0 ..< 12
        {
            let bottom = app.buttons["Done"].exists ? app.buttons["Done"].frame.minY : app.frame.maxY - 80
            if element.exists, element.isHittable, element.frame.minY > 100, element.frame.maxY < bottom
            {
                return
            }
            let down = element.exists && element.frame.minY < 100
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: down ? 0.43 : 0.65))
            let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: down ? 0.65 : 0.43))
            start.press(forDuration: 0.05, thenDragTo: end)
        }
        XCTFail("Settings control is outside the visible form: \(element.identifier), \(element.frame)")
    }

    /// A split sidebar can scroll independently. An offscreen category does not imply compact navigation.
    private static func revealCategory(_ category: XCUIElement, in app: XCUIApplication)
    {
        let sidebar = app.collectionViews.containing(.button, identifier: "settings-category-Fonts").firstMatch
        let table = app.tables.containing(.button, identifier: "settings-category-Fonts").firstMatch
        for _ in 0 ..< 4 where !category.exists || !category.isHittable
        {
            if sidebar.exists
            {
                sidebar.swipeUp()
            }
            else if table.exists
            {
                table.swipeUp()
            }
        }
    }
}
