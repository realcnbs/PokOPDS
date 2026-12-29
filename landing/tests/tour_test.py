"""Run with Python Playwright and Chromium against a local landing page URL."""
from shutil import which
import sys

from playwright.sync_api import expect, sync_playwright


with sync_playwright() as playwright:
    browser = playwright.chromium.launch(executable_path=which("chromium"))
    page = browser.new_page(viewport={"width": 375, "height": 667}, has_touch=True,
                            reduced_motion="reduce")
    page.goto(sys.argv[1])
    page.evaluate("document.fonts.ready")
    items = page.locator("[data-tour-item]")
    progress = page.locator('[data-title="Download progress"]')
    image = page.locator("#tour-image")
    for key in ("Enter", "Space"):
        progress.focus()
        page.keyboard.press(key)
        expect(progress).to_be_focused()
        expect(progress).to_be_in_viewport(ratio=1)
        assert progress.get_attribute("aria-pressed") == "true"
        page.keyboard.press("Tab")
        expect(progress).not_to_be_focused()

    for item in items.all():
        item.click()
        image.evaluate("img => img.decode()")
        assert image.get_attribute("src") == item.get_attribute("data-src")
        assert page.locator("#tour-title").text_content() == item.get_attribute("data-title")
        assert page.locator('[data-tour-item][aria-pressed="true"]').count() == 1
        expect(image).to_be_in_viewport(ratio=0.99)
    progress.tap()
    expect(image).to_be_in_viewport(ratio=0.99)
    assert image.get_attribute("src") == progress.get_attribute("data-src")
    print(sys.argv[1], items.count(), "tour items passed")
    browser.close()
