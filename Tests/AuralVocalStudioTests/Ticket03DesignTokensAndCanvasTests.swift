import XCTest
import UIKit
@testable import AuralVocalStudio

final class Ticket03DesignTokensAndCanvasTests: XCTestCase {
    
    // MARK: - 1. AvsTheme Color Tokens Tests
    
    func testAvsTheme_colorTokens_haveExpectedHexAndRgbaComponents() {
        // Helper to extract RGBA components
        func rgba(_ color: UIColor) -> (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            color.getRed(&r, green: &g, blue: &b, alpha: &a)
            return (r, g, b, a)
        }
        
        // Studio Void Background: #08090C (8, 9, 12)
        let voidRgba = rgba(AvsTheme.studioVoidBg)
        XCTAssertEqual(voidRgba.r, 8.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(voidRgba.g, 9.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(voidRgba.b, 12.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(voidRgba.a, 1.0, accuracy: 0.001)
        
        // Rack Chassis Surface: #111318 (17, 19, 24)
        let chassisRgba = rgba(AvsTheme.rackChassisSurface)
        XCTAssertEqual(chassisRgba.r, 17.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(chassisRgba.g, 19.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(chassisRgba.b, 24.0 / 255.0, accuracy: 0.01)
        
        // Oscilloscope Well: #08090C (8, 9, 12)
        let wellRgba = rgba(AvsTheme.oscilloscopeWellBg)
        XCTAssertEqual(wellRgba.r, 8.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(wellRgba.g, 9.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(wellRgba.b, 12.0 / 255.0, accuracy: 0.01)
        
        // Elevated Control: #1A1D24 (26, 29, 36)
        let elevatedRgba = rgba(AvsTheme.rackElevatedControl)
        XCTAssertEqual(elevatedRgba.r, 26.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(elevatedRgba.g, 29.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(elevatedRgba.b, 36.0 / 255.0, accuracy: 0.01)
        
        // Bezel Border: #1A1D24 (26, 29, 36)
        let bezelRgba = rgba(AvsTheme.bezelBorderStroke)
        XCTAssertEqual(bezelRgba.r, 26.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(bezelRgba.g, 29.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(bezelRgba.b, 36.0 / 255.0, accuracy: 0.01)
        
        // Bezel Top Highlight: #242834 (36, 40, 52)
        let highlightRgba = rgba(AvsTheme.bezelTopHighlight)
        XCTAssertEqual(highlightRgba.r, 36.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(highlightRgba.g, 40.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(highlightRgba.b, 52.0 / 255.0, accuracy: 0.01)
        
        // Aural Cyan Accent -> Aural Phosphor: #00F5D4 (0, 245, 212)
        let cyanRgba = rgba(AvsTheme.auralCyan)
        XCTAssertEqual(cyanRgba.r, 0.0, accuracy: 0.01)
        XCTAssertEqual(cyanRgba.g, 245.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(cyanRgba.b, 212.0 / 255.0, accuracy: 0.01)
        
        // Vocal Coral Accent -> Vocal Warmth: #FF5E6C (255, 94, 108)
        let coralRgba = rgba(AvsTheme.vocalCoral)
        XCTAssertEqual(coralRgba.r, 1.0, accuracy: 0.01)
        XCTAssertEqual(coralRgba.g, 94.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(coralRgba.b, 108.0 / 255.0, accuracy: 0.01)
        
        // Pitch Locked Emerald: #00E575 (0, 229, 117)
        let emeraldRgba = rgba(AvsTheme.pitchLockedEmerald)
        XCTAssertEqual(emeraldRgba.r, 0.0, accuracy: 0.01)
        XCTAssertEqual(emeraldRgba.g, 229.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(emeraldRgba.b, 117.0 / 255.0, accuracy: 0.01)
        
        // Amber Warning: #FFB020 (255, 176, 32)
        let amberRgba = rgba(AvsTheme.amberWarning)
        XCTAssertEqual(amberRgba.r, 1.0, accuracy: 0.01)
        XCTAssertEqual(amberRgba.g, 176.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(amberRgba.b, 32.0 / 255.0, accuracy: 0.01)
        
        // Crimson Error: #FF3B30 (255, 59, 48)
        let crimsonRgba = rgba(AvsTheme.crimsonError)
        XCTAssertEqual(crimsonRgba.r, 1.0, accuracy: 0.01)
        XCTAssertEqual(crimsonRgba.g, 59.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(crimsonRgba.b, 48.0 / 255.0, accuracy: 0.01)
        
        // Text Primary: #F5F6F8 (245, 246, 248)
        let textPriRgba = rgba(AvsTheme.textPrimary)
        XCTAssertEqual(textPriRgba.r, 245.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textPriRgba.g, 246.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textPriRgba.b, 248.0 / 255.0, accuracy: 0.01)
        
        // Text Secondary: #949AA8 (148, 154, 168)
        let textSecRgba = rgba(AvsTheme.textSecondary)
        XCTAssertEqual(textSecRgba.r, 148.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textSecRgba.g, 154.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textSecRgba.b, 168.0 / 255.0, accuracy: 0.01)
        
        // Text Muted: #565C6A (86, 92, 106)
        let textMutRgba = rgba(AvsTheme.textMuted)
        XCTAssertEqual(textMutRgba.r, 86.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textMutRgba.g, 92.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(textMutRgba.b, 106.0 / 255.0, accuracy: 0.01)
    }
    
    // MARK: - 2. Anti-Jitter Typography Tests
    
    func testAvsTheme_antiJitterTypography_monospacedMetrics() {
        XCTAssertEqual(AvsTheme.heroPitchFont.pointSize, 52)
        XCTAssertEqual(AvsTheme.screenHeaderFont.pointSize, 22)
        XCTAssertEqual(AvsTheme.moduleHeaderFont.pointSize, 11)
        XCTAssertEqual(AvsTheme.bodyPromptFont.pointSize, 15)
        XCTAssertEqual(AvsTheme.hardwarePadFont.pointSize, 17)
        XCTAssertEqual(AvsTheme.hardwarePadSubFont.pointSize, 11)
        XCTAssertEqual(AvsTheme.telemetryMonoFont.pointSize, 13)
        XCTAssertEqual(AvsTheme.subHeaderFont.pointSize, 13)
        
        // Anti-jitter validation: telemetry font characters must have identical horizontal width
        let font = AvsTheme.telemetryMonoFont
        let width1 = ("1" as NSString).size(withAttributes: [.font: font]).width
        let width8 = ("8" as NSString).size(withAttributes: [.font: font]).width
        let widthPlus = ("+" as NSString).size(withAttributes: [.font: font]).width
        let widthMinus = ("-" as NSString).size(withAttributes: [.font: font]).width
        
        XCTAssertEqual(width1, width8, accuracy: 0.001, "Monospaced digits must not jitter horizontally")
        XCTAssertEqual(widthPlus, widthMinus, accuracy: 0.001, "Signed telemetry symbols should have matched widths")
    }
    
    // MARK: - 3. AvsRackPanelView Tests
    
    func testAvsRackPanelView_chassisStylingAndCornerScrews() {
        let panel = AvsRackPanelView(frame: CGRect(x: 0, y: 0, width: 200, height: 120))
        
        XCTAssertEqual(panel.layer.cornerRadius, 14.0)
        XCTAssertEqual(panel.layer.borderWidth, 1.0)
        XCTAssertEqual(panel.backgroundColor, AvsTheme.rackChassisSurface)
        XCTAssertEqual(panel.layer.borderColor, AvsTheme.bezelBorderStroke.cgColor)
        XCTAssertFalse(panel.showsCornerScrews)
        
        // Enable screws
        panel.showsCornerScrews = true
        panel.layoutIfNeeded()
        
        XCTAssertTrue(panel.showsCornerScrews)
        XCTAssertEqual(panel.screwLayers.count, 4)
        for screw in panel.screwLayers {
            XCTAssertFalse(screw.isHidden)
            XCTAssertNotNil(screw.path)
            XCTAssertEqual(screw.fillColor, AvsTheme.textMuted.cgColor)
        }
        
        // Hide screws
        panel.showsCornerScrews = false
        for screw in panel.screwLayers {
            XCTAssertTrue(screw.isHidden)
        }
    }
    
    // MARK: - 4. AvsLedBadgeView Tests
    
    func testAvsLedBadgeView_pillStructureAndDynamicUpdate() {
        let badge = AvsLedBadgeView(title: "Stage A · Ear Mode", ledColor: AvsTheme.auralCyan)
        
        XCTAssertEqual(badge.layer.cornerRadius, 12.0)
        XCTAssertEqual(badge.layer.borderWidth, 1.0)
        XCTAssertEqual(badge.layer.borderColor, AvsTheme.bezelBorderStroke.cgColor)
        XCTAssertEqual(badge.backgroundColor, AvsTheme.rackElevatedControl)
        
        XCTAssertEqual(badge.currentTitle, "STAGE A · EAR MODE")
        XCTAssertEqual(badge.currentLedColor, AvsTheme.auralCyan)
        XCTAssertEqual(badge.ledDotView.layer.shadowColor, AvsTheme.auralCyan.cgColor)
        XCTAssertEqual(badge.ledDotView.layer.shadowRadius, 4.0)
        XCTAssertEqual(badge.ledDotView.layer.shadowOpacity, 0.85, accuracy: 0.01)
        
        // Dynamic update to Vocal Stage B
        badge.update(title: "Stage B · Vocal Reproduction", ledColor: AvsTheme.vocalCoral)
        XCTAssertEqual(badge.currentTitle, "STAGE B · VOCAL REPRODUCTION")
        XCTAssertEqual(badge.currentLedColor, AvsTheme.vocalCoral)
        XCTAssertEqual(badge.ledDotView.layer.shadowColor, AvsTheme.vocalCoral.cgColor)
    }
    
    // MARK: - 5. AvsHardwarePadButton Tests
    
    func testAvsHardwarePadButton_tactilePropertiesAndBorderAccents() {
        let pad = AvsHardwarePadButton(frame: CGRect(x: 0, y: 0, width: 140, height: 60))
        
        XCTAssertEqual(pad.layer.cornerRadius, 12.0)
        XCTAssertEqual(pad.layer.borderWidth, 1.2, accuracy: 0.01)
        XCTAssertEqual(pad.layer.borderColor, AvsTheme.bezelBorderStroke.cgColor)
        XCTAssertEqual(pad.backgroundColor, AvsTheme.rackElevatedControl)
        XCTAssertEqual(pad.titleColor(for: .normal), AvsTheme.textPrimary)
        
        // Highlight down state scales down and changes background
        pad.isHighlighted = true
        XCTAssertEqual(pad.transform.a, 0.96, accuracy: 0.02)
        XCTAssertEqual(pad.transform.d, 0.96, accuracy: 0.02)
        XCTAssertEqual(pad.backgroundColor, AvsTheme.bezelTopHighlight)
        
        // Highlight release restores
        pad.isHighlighted = false
        XCTAssertEqual(pad.transform, .identity)
        XCTAssertEqual(pad.backgroundColor, AvsTheme.rackElevatedControl)
        
        // Accent border update & reset
        pad.setAccentBorder(color: AvsTheme.auralCyan, width: 2.0)
        XCTAssertEqual(pad.layer.borderColor, AvsTheme.auralCyan.cgColor)
        XCTAssertEqual(pad.layer.borderWidth, 2.0)
        
        pad.resetBorder()
        XCTAssertEqual(pad.layer.borderColor, AvsTheme.bezelBorderStroke.cgColor)
        XCTAssertEqual(pad.layer.borderWidth, 1.2, accuracy: 0.01)
    }
    
    // MARK: - 6. AvsCentsGaugeBarView Tests
    
    func testAvsCentsGaugeBarView_needleDeflection_andSafeZoneIllumination() {
        let gauge = AvsCentsGaugeBarView(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
        gauge.layoutIfNeeded()
        
        // 1. Initial / nil cents state: needle centered, safe zone dimmed
        gauge.updateCents(nil, isMatched: false)
        XCTAssertEqual(gauge.needleCenterXConstraint.constant, 0.0)
        XCTAssertEqual(gauge.needleIndicator.backgroundColor, AvsTheme.textMuted)
        XCTAssertFalse(gauge.isWithinSafeZone)
        XCTAssertEqual(gauge.safeZoneView.layer.shadowOpacity, 0.0)
        
        // 2. Safe zone pitch lock at +10 cents (within ±35c)
        gauge.updateCents(10.0, isMatched: true)
        XCTAssertTrue(gauge.isWithinSafeZone)
        XCTAssertGreaterThan(gauge.needleCenterXConstraint.constant, 0.0)
        XCTAssertEqual(gauge.needleIndicator.backgroundColor, AvsTheme.pitchLockedEmerald)
        XCTAssertGreaterThan(gauge.safeZoneView.layer.shadowOpacity, 0.5)
        XCTAssertEqual(gauge.centerLabel.text, "+10c LOCKED ✓")
        
        // 3. Boundary: exactly +35.0 cents -> inside safe zone
        gauge.updateCents(35.0, isMatched: true)
        XCTAssertTrue(gauge.isWithinSafeZone)
        XCTAssertGreaterThan(gauge.safeZoneView.layer.shadowOpacity, 0.5)
        
        // 4. Boundary: exactly -35.0 cents -> inside safe zone
        gauge.updateCents(-35.0, isMatched: false)
        XCTAssertTrue(gauge.isWithinSafeZone)
        XCTAssertGreaterThan(gauge.safeZoneView.layer.shadowOpacity, 0.5)
        XCTAssertEqual(gauge.needleIndicator.backgroundColor, AvsTheme.vocalCoral)
        XCTAssertLessThan(gauge.needleCenterXConstraint.constant, 0.0)
        
        // 5. Outside safe zone at +36 cents -> dimmed safe zone
        gauge.updateCents(36.0, isMatched: false)
        XCTAssertFalse(gauge.isWithinSafeZone)
        XCTAssertEqual(gauge.safeZoneView.layer.shadowOpacity, 0.0)
        XCTAssertEqual(gauge.needleIndicator.backgroundColor, AvsTheme.vocalCoral)
        
        // 6. Max sharp deflection at +50 cents
        gauge.updateCents(50.0, isMatched: false)
        let maxDeflection = (gauge.trackView.bounds.width / 2.0) - 6.0
        XCTAssertEqual(gauge.needleCenterXConstraint.constant, maxDeflection, accuracy: 0.1)
        
        // 7. Max flat deflection at -50 cents
        gauge.updateCents(-50.0, isMatched: false)
        XCTAssertEqual(gauge.needleCenterXConstraint.constant, -maxDeflection, accuracy: 0.1)
        
        // 8. Clamping beyond ±50c
        gauge.updateCents(75.0, isMatched: false)
        XCTAssertEqual(gauge.needleCenterXConstraint.constant, maxDeflection, accuracy: 0.1)
        gauge.updateCents(-80.0, isMatched: false)
        XCTAssertEqual(gauge.needleCenterXConstraint.constant, -maxDeflection, accuracy: 0.1)
    }
    
    // MARK: - 7. RealTimePitchCanvasView Target Rails Tests
    
    func testRealTimePitchCanvasView_targetRailsThreeVisualStates() {
        let canvas = RealTimePitchCanvasView(frame: CGRect(x: 0, y: 0, width: 320, height: 200))
        
        // 3-note sequence (e.g. C3=48, E3=52, G3=55), with active index at 1
        canvas.configureTargets(midiSequence: [48, 52, 55], currentStepIndex: 1)
        canvas.layoutIfNeeded()
        
        XCTAssertEqual(canvas.targetNotes, [48, 52, 55])
        XCTAssertEqual(canvas.activeTargetIndex, 1)
        
        // Visual layers must have valid path representations
        XCTAssertNotNil(canvas.completedTrackLayer.path, "Completed track layer must render step 0")
        XCTAssertNotNil(canvas.activeTrackLayer.path, "Active track layer must render step 1")
        XCTAssertNotNil(canvas.pendingTrackLayer.path, "Pending track layer must render step 2")
        
        // Stroke and fill styling
        XCTAssertEqual(canvas.completedTrackLayer.strokeColor, AvsTheme.pitchLockedEmerald.withAlphaComponent(0.95).cgColor)
        XCTAssertEqual(canvas.activeTrackLayer.strokeColor, AvsTheme.auralCyan.cgColor)
        
        // Note axis labels must correspond to unique target notes
        XCTAssertEqual(canvas.noteAxisLabels.count, 3)
        let labelTexts = canvas.noteAxisLabels.compactMap { $0.text }
        XCTAssertTrue(labelTexts.contains("C3"))
        XCTAssertTrue(labelTexts.contains("E3"))
        XCTAssertTrue(labelTexts.contains("G3"))
    }
    
    // MARK: - 8. RealTimePitchCanvasView Vocal Fundamental Curve Tests
    
    func testRealTimePitchCanvasView_continuousVocalFundamentalCurveAndReset() {
        let canvas = RealTimePitchCanvasView(frame: CGRect(x: 0, y: 0, width: 320, height: 200))
        canvas.configureTargets(midiSequence: [60, 64], currentStepIndex: 0)
        canvas.layoutIfNeeded()
        
        // Initial state has no trace path
        XCTAssertNil(canvas.vocalTraceLayer.path)
        XCTAssertTrue(canvas.pitchHistory.isEmpty)
        
        // Single point doesn't create a line path yet
        canvas.appendDetectedMidiFloat(60.0)
        XCTAssertEqual(canvas.pitchHistory.count, 1)
        XCTAssertNil(canvas.vocalTraceLayer.path)
        
        // Second point forms continuous curve
        canvas.appendDetectedMidiFloat(60.25)
        XCTAssertEqual(canvas.pitchHistory.count, 2)
        XCTAssertNotNil(canvas.vocalTraceLayer.path)
        XCTAssertEqual(canvas.vocalTraceLayer.strokeColor, AvsTheme.vocalCoral.cgColor)
        XCTAssertEqual(canvas.vocalTraceLayer.lineWidth, 3.0)
        
        // Streaming multiple points
        for i in 1...150 {
            canvas.appendDetectedMidiFloat(60.0 + CGFloat(i % 5) * 0.5)
        }
        
        // Check history capping at maxHistoryPoints (110)
        XCTAssertEqual(canvas.pitchHistory.count, canvas.maxHistoryPoints)
        XCTAssertNotNil(canvas.vocalTraceLayer.path)
        
        // Appending nil during silence stores nil and avoids phantom flat lines
        canvas.appendDetectedMidiFloat(nil)
        XCTAssertNil(canvas.pitchHistory.last!)
        
        // Reset trace clears data and layer
        canvas.resetTrace()
        XCTAssertTrue(canvas.pitchHistory.isEmpty)
        XCTAssertNil(canvas.vocalTraceLayer.path)
        
        // Display link controls 60FPS animation updates
        XCTAssertFalse(canvas.isDisplayLinkActive)
        canvas.startDisplayLink()
        XCTAssertTrue(canvas.isDisplayLinkActive)
        canvas.stopDisplayLink()
        XCTAssertFalse(canvas.isDisplayLinkActive)
    }
}
