import XCTest
import UIKit
@testable import AuralVocalStudio

final class ObsidianTactilePadButtonTests: XCTestCase {
    
    // MARK: - Helpers
    
    private func rgba(_ color: UIColor) -> (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (r, g, b, a)
    }
    
    // MARK: - 1. Standard Tactile Pad Style (Min 50pt Height Floor)
    
    func testStandardTactilePad_initialPropertiesAndTokens() {
        let button = AvsTactilePadButton(style: .standardTactile)
        
        XCTAssertEqual(button.style, .standardTactile)
        XCTAssertEqual(button.layer.cornerRadius, AvsTheme.cornerRadiusMd) // 14pt
        XCTAssertEqual(button.layer.cornerCurve, .continuous)
        
        // 0.5pt hairline border
        XCTAssertEqual(button.layer.borderWidth, 0.5, accuracy: 0.01)
        
        // Resting background: #1A1D24
        let bg = rgba(button.backgroundColor ?? .clear)
        let expectedBg = rgba(AvsTheme.obsidianElevated)
        XCTAssertEqual(bg.r, expectedBg.r, accuracy: 0.01)
        XCTAssertEqual(bg.g, expectedBg.g, accuracy: 0.01)
        XCTAssertEqual(bg.b, expectedBg.b, accuracy: 0.01)
        
        // Ambient shadow for elevation
        XCTAssertEqual(button.layer.shadowRadius, 4.0, accuracy: 0.1)
        XCTAssertEqual(button.layer.shadowOpacity, 0.35, accuracy: 0.05)
        XCTAssertEqual(button.layer.shadowOffset, CGSize(width: 0, height: 2))
        
        // Minimum height constraint & intrinsic size
        XCTAssertGreaterThanOrEqual(button.intrinsicContentSize.height, 50.0)
    }
    
    func testStandardTactilePad_touchDownSpringScaleAndColorShift() {
        let button = AvsTactilePadButton(style: .standardTactile)
        button.layoutIfNeeded()
        
        // Touch down / highlight
        button.isHighlighted = true
        XCTAssertEqual(button.transform.a, 0.96, accuracy: 0.02)
        XCTAssertEqual(button.transform.d, 0.96, accuracy: 0.02)
        
        let pressedBg = rgba(button.backgroundColor ?? .clear)
        let expectedPressed = rgba(AvsTheme.obsidianPressed)
        XCTAssertEqual(pressedBg.r, expectedPressed.r, accuracy: 0.01)
        XCTAssertEqual(pressedBg.g, expectedPressed.g, accuracy: 0.01)
        XCTAssertEqual(pressedBg.b, expectedPressed.b, accuracy: 0.01)
        
        // Touch release restores
        button.isHighlighted = false
        XCTAssertEqual(button.transform, .identity)
        
        let restoredBg = rgba(button.backgroundColor ?? .clear)
        let expectedRestored = rgba(AvsTheme.obsidianElevated)
        XCTAssertEqual(restoredBg.r, expectedRestored.r, accuracy: 0.01)
        XCTAssertEqual(restoredBg.g, expectedRestored.g, accuracy: 0.01)
        XCTAssertEqual(restoredBg.b, expectedRestored.b, accuracy: 0.01)
    }
    
    // MARK: - 2. Primary Workout CTA Style (Min 54pt Height & Luminous Bloom)
    
    func testPrimaryWorkoutCTA_initialPropertiesAndGlowTokens() {
        let cta = AvsTactilePadButton(style: .primaryWorkout)
        
        XCTAssertEqual(cta.style, .primaryWorkout)
        XCTAssertEqual(cta.layer.cornerRadius, AvsTheme.cornerRadiusMd)
        XCTAssertEqual(cta.layer.cornerCurve, .continuous)
        
        // Minimum height constraint & intrinsic size floor
        XCTAssertGreaterThanOrEqual(cta.intrinsicContentSize.height, 54.0)
        
        // Aural Phosphor luminous background #00F5D4
        let bg = rgba(cta.backgroundColor ?? .clear)
        let phosphor = rgba(AvsTheme.auralPhosphor)
        XCTAssertEqual(bg.r, phosphor.r, accuracy: 0.01)
        XCTAssertEqual(bg.g, phosphor.g, accuracy: 0.01)
        XCTAssertEqual(bg.b, phosphor.b, accuracy: 0.01)
        
        // Soft Gaussian bloom shadow (radius 8..12, opacity 0.25..0.35)
        XCTAssertGreaterThanOrEqual(cta.layer.shadowRadius, 8.0)
        XCTAssertLessThanOrEqual(cta.layer.shadowRadius, 12.0)
        XCTAssertGreaterThanOrEqual(cta.layer.shadowOpacity, 0.25)
        XCTAssertLessThanOrEqual(cta.layer.shadowOpacity, 0.35)
        XCTAssertEqual(cta.layer.shadowOffset, .zero)
        
        let shadowColor = rgba(UIColor(cgColor: cta.layer.shadowColor ?? UIColor.clear.cgColor))
        XCTAssertEqual(shadowColor.r, phosphor.r, accuracy: 0.02)
        XCTAssertEqual(shadowColor.g, phosphor.g, accuracy: 0.02)
        XCTAssertEqual(shadowColor.b, phosphor.b, accuracy: 0.02)
    }
    
    func testPrimaryWorkoutCTA_touchDownSpringScaleDamping() {
        let cta = AvsTactilePadButton(style: .primaryWorkout)
        
        cta.isHighlighted = true
        XCTAssertEqual(cta.transform.a, 0.96, accuracy: 0.02)
        XCTAssertEqual(cta.transform.d, 0.96, accuracy: 0.02)
        
        cta.isHighlighted = false
        XCTAssertEqual(cta.transform, .identity)
    }
    
    // MARK: - 3. Minimum Height Constraint Enforcement in Auto Layout
    
    func testAutoLayout_heightEnforcement_satisfiesTactilePadFloor() {
        let standardButton = AvsTactilePadButton(style: .standardTactile)
        let primaryCTA = AvsTactilePadButton(style: .primaryWorkout)
        
        let hostView = UIView(frame: CGRect(x: 0, y: 0, width: 375, height: 600))
        standardButton.translatesAutoresizingMaskIntoConstraints = false
        primaryCTA.translatesAutoresizingMaskIntoConstraints = false
        hostView.addSubview(standardButton)
        hostView.addSubview(primaryCTA)
        
        NSLayoutConstraint.activate([
            standardButton.topAnchor.constraint(equalTo: hostView.topAnchor, constant: 20),
            standardButton.leadingAnchor.constraint(equalTo: hostView.leadingAnchor, constant: 20),
            standardButton.trailingAnchor.constraint(equalTo: hostView.trailingAnchor, constant: -20),
            
            primaryCTA.topAnchor.constraint(equalTo: standardButton.bottomAnchor, constant: 20),
            primaryCTA.leadingAnchor.constraint(equalTo: hostView.leadingAnchor, constant: 20),
            primaryCTA.trailingAnchor.constraint(equalTo: hostView.trailingAnchor, constant: -20)
        ])
        
        hostView.layoutIfNeeded()
        
        XCTAssertGreaterThanOrEqual(standardButton.bounds.height, 50.0, "Standard tactile button must enforce >= 50pt floor")
        XCTAssertGreaterThanOrEqual(primaryCTA.bounds.height, 54.0, "Primary workout CTA must enforce >= 54pt floor")
    }
    
    // MARK: - 4. Two-Line Layout Option (Title and Monospaced Telemetry Captions)
    
    func testTwoLineLayout_configureTitleAndTelemetry() {
        let button = AvsTactilePadButton(style: .standardTactile)
        button.configure(title: "Major 3rd", telemetry: "+400c")
        
        XCTAssertEqual(button.primaryTitleLabel.text, "Major 3rd")
        XCTAssertEqual(button.telemetryCaptionLabel.text, "+400c")
        XCTAssertFalse(button.telemetryCaptionLabel.isHidden)
        
        // Monospace telemetry font check
        let mono = button.telemetryCaptionLabel.font
        let width0 = ("0" as NSString).size(withAttributes: [.font: mono]).width
        let width5 = ("5" as NSString).size(withAttributes: [.font: mono]).width
        XCTAssertEqual(width0, width5, accuracy: 0.001, "Telemetry caption must be strictly monospaced")
        
        // Primary text colors
        let titleColor = rgba(button.primaryTitleLabel.textColor)
        let expectedTitle = rgba(AvsTheme.textPrimary)
        XCTAssertEqual(titleColor.r, expectedTitle.r, accuracy: 0.01)
        XCTAssertEqual(titleColor.g, expectedTitle.g, accuracy: 0.01)
        XCTAssertEqual(titleColor.b, expectedTitle.b, accuracy: 0.01)
    }
    
    func testSingleLineLayout_hidesTelemetryWhenNilOrEmpty() {
        let button = AvsTactilePadButton(style: .standardTactile)
        button.configure(title: "Start Drill")
        
        XCTAssertEqual(button.primaryTitleLabel.text, "Start Drill")
        XCTAssertTrue(button.telemetryCaptionLabel.isHidden)
    }
    
    func testPrimaryWorkoutCTA_typographyColors() {
        let cta = AvsTactilePadButton(style: .primaryWorkout)
        cta.configure(title: "Lock In Pitch", telemetry: "READY")
        
        // Title color in primary CTA must be obsidian void (#08090C) for high contrast on Aural Phosphor
        let titleColor = rgba(cta.primaryTitleLabel.textColor)
        let voidColor = rgba(AvsTheme.obsidianVoid)
        XCTAssertEqual(titleColor.r, voidColor.r, accuracy: 0.01)
        XCTAssertEqual(titleColor.g, voidColor.g, accuracy: 0.01)
        XCTAssertEqual(titleColor.b, voidColor.b, accuracy: 0.01)
    }
    
    func testSetTitleCompatibility_parsesMultilineNewlineAutomatically() {
        let button = AvsTactilePadButton(style: .standardTactile)
        button.setTitle("Perfect 5th\n+700c", for: .normal)
        
        XCTAssertEqual(button.primaryTitleLabel.text, "Perfect 5th")
        XCTAssertEqual(button.telemetryCaptionLabel.text, "+700c")
        XCTAssertFalse(button.telemetryCaptionLabel.isHidden)
        XCTAssertEqual(button.title(for: .normal), "Perfect 5th\n+700c")
    }
    
    // MARK: - 5. Accent Border and Reset
    
    func testAccentBorder_configureAndReset() {
        let button = AvsTactilePadButton(style: .standardTactile)
        
        button.setAccentBorder(color: AvsTheme.pitchLockEmerald, width: 2.0)
        XCTAssertEqual(button.layer.borderColor, AvsTheme.pitchLockEmerald.cgColor)
        XCTAssertEqual(button.layer.borderWidth, 2.0)
        
        button.resetBorder()
        XCTAssertEqual(button.layer.borderWidth, 0.5, accuracy: 0.01)
        XCTAssertEqual(button.layer.borderColor, AvsTheme.borderInnerGlow.cgColor)
    }
    
    // MARK: - 6. Top Highlight Hairline (DESIGN.md L2 Raised Control Surface)
    
    func testTopHighlightHairline_standardTactileHasHairline_primaryWorkoutHidesHairline() {
        let button = AvsTactilePadButton(style: .standardTactile)
        button.frame = CGRect(x: 0, y: 0, width: 200, height: 50)
        button.layoutIfNeeded()
        
        XCTAssertFalse(button.topHighlightLayer.isHidden)
        XCTAssertEqual(button.topHighlightLayer.lineWidth, 0.5, accuracy: 0.01)
        
        let highlightColor = rgba(UIColor(cgColor: button.topHighlightLayer.strokeColor ?? UIColor.clear.cgColor))
        let expectedColor = rgba(UIColor.white.withAlphaComponent(0.12))
        XCTAssertEqual(highlightColor.r, expectedColor.r, accuracy: 0.01)
        XCTAssertEqual(highlightColor.g, expectedColor.g, accuracy: 0.01)
        XCTAssertEqual(highlightColor.b, expectedColor.b, accuracy: 0.01)
        XCTAssertEqual(highlightColor.a, expectedColor.a, accuracy: 0.02)
        
        let cta = AvsTactilePadButton(style: .primaryWorkout)
        cta.frame = CGRect(x: 0, y: 0, width: 200, height: 54)
        cta.layoutIfNeeded()
        XCTAssertTrue(cta.topHighlightLayer.isHidden)
    }
    
    // MARK: - 7. UIControl.State Respecting setTitle & Non-Destructive Overrides
    
    func testSetTitle_respectsControlState_withoutDestructiveOverride() {
        let button = AvsTactilePadButton(style: .standardTactile)
        button.configure(title: "Save", telemetry: "CTRL+S")
        
        XCTAssertEqual(button.primaryTitleLabel.text, "Save")
        XCTAssertEqual(button.telemetryCaptionLabel.text, "CTRL+S")
        
        // Setting title for .highlighted does not destroy .normal title
        button.setTitle("Saving...", for: .highlighted)
        XCTAssertEqual(button.title(for: .normal), "Save\nCTRL+S")
        XCTAssertEqual(button.title(for: .highlighted), "Saving...")
        
        // In normal state, title remains "Save"
        XCTAssertEqual(button.primaryTitleLabel.text, "Save")
        
        // When highlighted, primaryTitleLabel shows highlighted title
        button.isHighlighted = true
        XCTAssertEqual(button.primaryTitleLabel.text, "Saving...")
        
        // When unhighlighted, restores "Save"
        button.isHighlighted = false
        XCTAssertEqual(button.primaryTitleLabel.text, "Save")
    }

    // MARK: - 8. AvsHardwarePadButton Compatibility
    
    func testAvsHardwarePadButton_inheritsFromAvsTactilePadButton() {
        let pad = AvsHardwarePadButton(frame: CGRect(x: 0, y: 0, width: 140, height: 60))
        XCTAssertTrue(pad is AvsTactilePadButton)
        XCTAssertGreaterThanOrEqual(pad.intrinsicContentSize.height, 50.0)
    }
}
