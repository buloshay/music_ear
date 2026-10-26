import XCTest
import UIKit
@testable import AuralVocalStudio

final class ObsidianDesignTokensAndCardTests: XCTestCase {
    
    // MARK: - Helpers
    
    private func rgba(_ color: UIColor) -> (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (r, g, b, a)
    }
    
    private func relativeLuminance(_ color: UIColor) -> CGFloat {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        
        func adjust(_ channel: CGFloat) -> CGFloat {
            return (channel <= 0.04045) ? (channel / 12.92) : pow((channel + 0.055) / 1.055, 2.4)
        }
        
        let rL = adjust(r)
        let gL = adjust(g)
        let bL = adjust(b)
        
        return 0.2126 * rL + 0.7152 * gL + 0.0722 * bL
    }
    
    private func contrastRatio(foreground: UIColor, background: UIColor) -> CGFloat {
        let l1 = relativeLuminance(foreground)
        let l2 = relativeLuminance(background)
        let lighter = max(l1, l2)
        let darker = min(l1, l2)
        return (lighter + 0.05) / (darker + 0.05)
    }
    
    // MARK: - 1. Obsidian Deep Space OLED Color Tokens
    
    func testObsidianColorTokens_matchDesignSystemPalette() {
        // L0 Void: #08090C (8, 9, 12)
        let void = rgba(AvsTheme.obsidianVoid)
        XCTAssertEqual(void.r, 8.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(void.g, 9.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(void.b, 12.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(void.a, 1.0, accuracy: 0.001)
        
        // L1 Surface: #111318 (17, 19, 24)
        let surface = rgba(AvsTheme.obsidianSurface)
        XCTAssertEqual(surface.r, 17.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(surface.g, 19.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(surface.b, 24.0 / 255.0, accuracy: 0.01)
        
        // L2 Elevated: #1A1D24 (26, 29, 36)
        let elevated = rgba(AvsTheme.obsidianElevated)
        XCTAssertEqual(elevated.r, 26.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(elevated.g, 29.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(elevated.b, 36.0 / 255.0, accuracy: 0.01)
        
        // L3 Pressed: #242834 (36, 40, 52)
        let pressed = rgba(AvsTheme.obsidianPressed)
        XCTAssertEqual(pressed.r, 36.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(pressed.g, 40.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(pressed.b, 52.0 / 255.0, accuracy: 0.01)
        
        // Inner Glow Rim: rgba(255, 255, 255, 0.08)
        let innerGlow = rgba(AvsTheme.borderInnerGlow)
        XCTAssertEqual(innerGlow.r, 1.0, accuracy: 0.01)
        XCTAssertEqual(innerGlow.g, 1.0, accuracy: 0.01)
        XCTAssertEqual(innerGlow.b, 1.0, accuracy: 0.01)
        XCTAssertEqual(innerGlow.a, 0.08, accuracy: 0.01)
        
        // Phosphor Glow Rim: rgba(0, 245, 212, 0.16)
        let phosphorGlow = rgba(AvsTheme.borderPhosphorGlow)
        XCTAssertEqual(phosphorGlow.r, 0.0, accuracy: 0.01)
        XCTAssertEqual(phosphorGlow.g, 245.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(phosphorGlow.b, 212.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(phosphorGlow.a, 0.16, accuracy: 0.01)
        
        // Signal: Aural Phosphor #00F5D4 (0, 245, 212)
        let phosphor = rgba(AvsTheme.auralPhosphor)
        XCTAssertEqual(phosphor.r, 0.0, accuracy: 0.01)
        XCTAssertEqual(phosphor.g, 245.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(phosphor.b, 212.0 / 255.0, accuracy: 0.01)
        
        // Signal: Vocal Warmth #FF5E6C (255, 94, 108)
        let warmth = rgba(AvsTheme.vocalWarmth)
        XCTAssertEqual(warmth.r, 1.0, accuracy: 0.01)
        XCTAssertEqual(warmth.g, 94.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(warmth.b, 108.0 / 255.0, accuracy: 0.01)
        
        // Status: Pitch Lock Emerald #00E575 (0, 229, 117)
        let emerald = rgba(AvsTheme.pitchLockEmerald)
        XCTAssertEqual(emerald.r, 0.0, accuracy: 0.01)
        XCTAssertEqual(emerald.g, 229.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(emerald.b, 117.0 / 255.0, accuracy: 0.01)
        
        // Status: Amber Warning #FFB020 (255, 176, 32)
        let amber = rgba(AvsTheme.amberWarning)
        XCTAssertEqual(amber.r, 1.0, accuracy: 0.01)
        XCTAssertEqual(amber.g, 176.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(amber.b, 32.0 / 255.0, accuracy: 0.01)
        
        // Status: Crimson Alert #FF3B30 (255, 59, 48)
        let crimson = rgba(AvsTheme.crimsonAlert)
        XCTAssertEqual(crimson.r, 1.0, accuracy: 0.01)
        XCTAssertEqual(crimson.g, 59.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(crimson.b, 48.0 / 255.0, accuracy: 0.01)
        
        // Text Primary: #F5F6F8 (245, 246, 248)
        let textPri = rgba(AvsTheme.textPrimary)
        XCTAssertEqual(textPri.r, 245.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textPri.g, 246.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textPri.b, 248.0 / 255.0, accuracy: 0.01)
        
        // Text Secondary: #949AA8 (148, 154, 168)
        let textSec = rgba(AvsTheme.textSecondary)
        XCTAssertEqual(textSec.r, 148.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textSec.g, 154.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textSec.b, 168.0 / 255.0, accuracy: 0.01)
        
        // Text Tertiary: #565C6A (86, 92, 106)
        let textTer = rgba(AvsTheme.textTertiary)
        XCTAssertEqual(textTer.r, 86.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textTer.g, 92.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textTer.b, 106.0 / 255.0, accuracy: 0.01)
    }
    
    // MARK: - 2. Backward Compatibility Token Aliases
    
    func testBackwardCompatibleColorAliases_resolveToObsidianTokens() {
        XCTAssertEqual(AvsTheme.studioVoidBg, AvsTheme.obsidianVoid)
        XCTAssertEqual(AvsTheme.rackChassisSurface, AvsTheme.obsidianSurface)
        XCTAssertEqual(AvsTheme.oscilloscopeWellBg, AvsTheme.obsidianVoid)
        XCTAssertEqual(AvsTheme.rackElevatedControl, AvsTheme.obsidianElevated)
        XCTAssertEqual(AvsTheme.auralCyan, AvsTheme.auralPhosphor)
        XCTAssertEqual(AvsTheme.vocalCoral, AvsTheme.vocalWarmth)
        XCTAssertEqual(AvsTheme.pitchLockedEmerald, AvsTheme.pitchLockEmerald)
        XCTAssertEqual(AvsTheme.crimsonError, AvsTheme.crimsonAlert)
        XCTAssertEqual(AvsTheme.textMuted, AvsTheme.textTertiary)
    }
    
    // MARK: - 3. Typography Scales
    
    func testTypographyScales_pointSizesAndAntiJitterMono() {
        // SF Pro Scale
        XCTAssertEqual(AvsTheme.displayLargeFont.pointSize, 28)
        XCTAssertEqual(AvsTheme.title1Font.pointSize, 22)
        XCTAssertEqual(AvsTheme.headlineFont.pointSize, 17)
        XCTAssertEqual(AvsTheme.bodyFont.pointSize, 15)
        XCTAssertEqual(AvsTheme.subheadlineFont.pointSize, 13)
        XCTAssertEqual(AvsTheme.footnoteFont.pointSize, 11)
        XCTAssertEqual(AvsTheme.captionFont.pointSize, 11)
        
        // SF Mono Scale
        XCTAssertEqual(AvsTheme.heroPitchMonoFont.pointSize, 52)
        XCTAssertEqual(AvsTheme.telemetryMediumMonoFont.pointSize, 13)
        XCTAssertEqual(AvsTheme.telemetryMicroMonoFont.pointSize, 11)
        
        // Monospace anti-jitter check
        let mono = AvsTheme.telemetryMediumMonoFont
        let width0 = ("0" as NSString).size(withAttributes: [.font: mono]).width
        let width5 = ("5" as NSString).size(withAttributes: [.font: mono]).width
        let width8 = ("8" as NSString).size(withAttributes: [.font: mono]).width
        XCTAssertEqual(width0, width5, accuracy: 0.001)
        XCTAssertEqual(width5, width8, accuracy: 0.001)
    }
    
    // MARK: - 4. WCAG Contrast Ratios
    
    func testWCAGContrastRatio_primaryTextAgainstObsidianVoid_exceeds15to1() {
        let ratioPrimary = contrastRatio(foreground: AvsTheme.textPrimary, background: AvsTheme.obsidianVoid)
        // Must exceed 15:1 per ticket spec and DESIGN.md (>18:1 expected)
        XCTAssertGreaterThan(ratioPrimary, 15.0, "Primary text must exceed 15:1 contrast against obsidian void")
        
        // Secondary text must exceed 6:1 per DESIGN.md
        let ratioSecondary = contrastRatio(foreground: AvsTheme.textSecondary, background: AvsTheme.obsidianVoid)
        XCTAssertGreaterThan(ratioSecondary, 6.0, "Secondary text must exceed 6:1 contrast against obsidian void")
        
        // Aural Phosphor accent must exceed 7:1 against obsidian void
        let ratioPhosphor = contrastRatio(foreground: AvsTheme.auralPhosphor, background: AvsTheme.obsidianVoid)
        XCTAssertGreaterThan(ratioPhosphor, 7.0, "Aural Phosphor must exceed 7:1 contrast against obsidian void")
    }
    
    // MARK: - 5. AvsObsidianCardView Architecture
    
    func testAvsObsidianCardView_materialStackAndContinuousCurvature() {
        let card = AvsObsidianCardView(frame: CGRect(x: 0, y: 0, width: 320, height: 160))
        card.layoutIfNeeded()
        
        // Corner curvature & radius
        XCTAssertEqual(card.layer.cornerCurve, CALayerCornerCurve.continuous)
        XCTAssertEqual(card.layer.cornerRadius, 16.0)
        XCTAssertTrue(card.clipsToBounds)
        
        // 0.5pt inner glow rim
        XCTAssertEqual(card.layer.borderWidth, 0.5)
        XCTAssertEqual(card.layer.borderColor, AvsTheme.borderInnerGlow.cgColor)
        
        // Blur effect view check
        XCTAssertNotNil(card.blurEffectView)
        XCTAssertTrue(card.blurEffectView.effect is UIBlurEffect)
        
        // Tint overlay check
        XCTAssertNotNil(card.tintOverlayView)
        let overlayColor = rgba(card.tintOverlayView.backgroundColor ?? .clear)
        let surfaceColor = rgba(AvsTheme.obsidianSurface)
        XCTAssertEqual(overlayColor.r, surfaceColor.r, accuracy: 0.01)
        XCTAssertEqual(overlayColor.g, surfaceColor.g, accuracy: 0.01)
        XCTAssertEqual(overlayColor.b, surfaceColor.b, accuracy: 0.01)
        XCTAssertEqual(overlayColor.a, 0.70, accuracy: 0.05)
        
        // Content view container
        XCTAssertNotNil(card.contentView)
        let sampleLabel = UILabel()
        sampleLabel.text = "Studio Plaque"
        card.contentView.addSubview(sampleLabel)
        XCTAssertTrue(card.contentView.subviews.contains(sampleLabel))
        
        // Dynamic border accenting
        card.setAccentBorder(color: AvsTheme.auralPhosphor, width: 1.0)
        XCTAssertEqual(card.layer.borderColor, AvsTheme.auralPhosphor.cgColor)
        XCTAssertEqual(card.layer.borderWidth, 1.0)
        
        // Reset border
        card.resetBorder()
        XCTAssertEqual(card.layer.borderColor, AvsTheme.borderInnerGlow.cgColor)
        XCTAssertEqual(card.layer.borderWidth, 0.5)
    }
    
    // MARK: - 6. Corner Screw Deprecation in AvsRackPanelView
    
    func testAvsRackPanelView_cornerScrewsDeprecated_maintainsFallbackCompatibility() {
        let panel = AvsRackPanelView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        // Verify deprecated property still exists and can be toggled without runtime crash
        XCTAssertFalse(panel.showsCornerScrews)
        panel.showsCornerScrews = true
        XCTAssertTrue(panel.showsCornerScrews)
        XCTAssertEqual(panel.screwLayers.count, 4)
    }
}
