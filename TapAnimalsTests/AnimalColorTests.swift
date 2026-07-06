import XCTest
import UIKit
import SwiftUI
@testable import TapAnimals

/// Validates that every Animal's gradient colours are well-formed and distinct
/// enough to produce a visible gradient on screen.
final class AnimalColorTests: XCTestCase {

    // MARK: - Helpers

    /// Extracts RGBA components from a SwiftUI Color via UIColor.
    /// Returns nil if the color space does not support RGBA decomposition.
    private func components(of color: Color) -> (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat)? {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        return (r, g, b, a)
    }

    // MARK: - Component range

    /// All RGB components must be in [0, 1] — values outside this range indicate
    /// a data-entry error in AnimalData.swift.
    func testTopColorComponentsAreInValidRange() {
        for animal in Animal.all {
            guard let c = components(of: animal.topColor) else {
                XCTFail("\(animal.name): topColor could not be decomposed")
                continue
            }
            XCTAssertGreaterThanOrEqual(c.r, 0.0, "\(animal.name) topColor red < 0")
            XCTAssertLessThanOrEqual(c.r,    1.0, "\(animal.name) topColor red > 1")
            XCTAssertGreaterThanOrEqual(c.g, 0.0, "\(animal.name) topColor green < 0")
            XCTAssertLessThanOrEqual(c.g,    1.0, "\(animal.name) topColor green > 1")
            XCTAssertGreaterThanOrEqual(c.b, 0.0, "\(animal.name) topColor blue < 0")
            XCTAssertLessThanOrEqual(c.b,    1.0, "\(animal.name) topColor blue > 1")
        }
    }

    func testBottomColorComponentsAreInValidRange() {
        for animal in Animal.all {
            guard let c = components(of: animal.bottomColor) else {
                XCTFail("\(animal.name): bottomColor could not be decomposed")
                continue
            }
            XCTAssertGreaterThanOrEqual(c.r, 0.0, "\(animal.name) bottomColor red < 0")
            XCTAssertLessThanOrEqual(c.r,    1.0, "\(animal.name) bottomColor red > 1")
            XCTAssertGreaterThanOrEqual(c.g, 0.0, "\(animal.name) bottomColor green < 0")
            XCTAssertLessThanOrEqual(c.g,    1.0, "\(animal.name) bottomColor green > 1")
            XCTAssertGreaterThanOrEqual(c.b, 0.0, "\(animal.name) bottomColor blue < 0")
            XCTAssertLessThanOrEqual(c.b,    1.0, "\(animal.name) bottomColor blue > 1")
        }
    }

    // MARK: - Gradient visibility

    /// topColor and bottomColor must differ so there is an actual gradient.
    /// We check that at least one component differs by ≥ 0.05 (i.e. ~5 % of
    /// full scale) — enough to be perceptible on screen.
    func testTopAndBottomColorsProduceVisibleGradient() {
        let minDelta: CGFloat = 0.05
        for animal in Animal.all {
            guard
                let top = components(of: animal.topColor),
                let bot = components(of: animal.bottomColor)
            else {
                XCTFail("\(animal.name): could not decompose colors")
                continue
            }
            let maxDiff = max(
                abs(top.r - bot.r),
                abs(top.g - bot.g),
                abs(top.b - bot.b)
            )
            XCTAssertGreaterThanOrEqual(maxDiff, minDelta,
                "\(animal.name): topColor and bottomColor are nearly identical " +
                "(max channel delta \(String(format: "%.3f", maxDiff))) — " +
                "gradient will not be visible")
        }
    }

    // MARK: - Alpha

    /// Both gradient colours must be fully opaque (alpha == 1.0) — semi-transparent
    /// gradient stops would show the system background bleeding through.
    func testGradientColorsAreOpaque() {
        for animal in Animal.all {
            if let top = components(of: animal.topColor) {
                XCTAssertEqual(top.a, 1.0, accuracy: 0.01,
                    "\(animal.name) topColor has non-opaque alpha \(top.a)")
            }
            if let bot = components(of: animal.bottomColor) {
                XCTAssertEqual(bot.a, 1.0, accuracy: 0.01,
                    "\(animal.name) bottomColor has non-opaque alpha \(bot.a)")
            }
        }
    }

    // MARK: - Brightness (toddler-friendliness)

    /// Cards are for toddlers — colours should be reasonably bright.
    /// We check that each gradient stop has a relative luminance ≥ 0.05
    /// (i.e. not near-black) so cards are visually engaging.
    func testGradientColorsAreSufficientlyBright() {
        let minLuminance: CGFloat = 0.05

        func relativeLuminance(_ c: (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat)) -> CGFloat {
            // sRGB → linear, then standard luminance coefficients (WCAG formula)
            func linearise(_ v: CGFloat) -> CGFloat {
                v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linearise(c.r)
                 + 0.7152 * linearise(c.g)
                 + 0.0722 * linearise(c.b)
        }

        for animal in Animal.all {
            if let top = components(of: animal.topColor) {
                let lum = relativeLuminance(top)
                XCTAssertGreaterThanOrEqual(lum, minLuminance,
                    "\(animal.name) topColor is very dark (luminance \(String(format: "%.3f", lum)))")
            }
            if let bot = components(of: animal.bottomColor) {
                let lum = relativeLuminance(bot)
                XCTAssertGreaterThanOrEqual(lum, minLuminance,
                    "\(animal.name) bottomColor is very dark (luminance \(String(format: "%.3f", lum)))")
            }
        }
    }
}
