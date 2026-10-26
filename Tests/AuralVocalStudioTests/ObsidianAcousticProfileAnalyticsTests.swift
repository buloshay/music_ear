import XCTest
import UIKit
@testable import AuralVocalStudio

final class ObsidianAcousticProfileAnalyticsTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_ObsidianAnalytics_Tests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
        testStore = AvsAcousticPersistenceStore(directoryURL: tempDirectoryURL)
    }
    
    override func tearDown() {
        testStore = nil
        if let temp = tempDirectoryURL {
            try? FileManager.default.removeItem(at: temp)
        }
        super.tearDown()
    }
    
    // MARK: - 1. Title, Navigation, and Obsidian Canvas Background
    
    func testAnalytics_navigationTitle_andObsidianVoidBackground() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        XCTAssertEqual(analyticsVC.title, "Acoustic Profile", "Screen title must match Obsidian English specification")
        XCTAssertEqual(analyticsVC.navigationItem.title, "Acoustic Profile", "Navigation item title must match Obsidian English specification")
        XCTAssertEqual(analyticsVC.view.backgroundColor, AvsTheme.obsidianVoid, "Canvas background must be Obsidian Void (L0 #08090C)")
    }
    
    // MARK: - 2. Dual KPI Summary Cards (AvsObsidianCardView)
    
    func testAnalytics_dualKpiCards_areObsidianCardViews_withMonospacedPercentages() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        // Both KPI cards must be AvsObsidianCardView with continuous corner radius
        XCTAssertNotNil(analyticsVC.earKpiCard.blurEffectView, "earKpiCard must have blurEffectView from AvsObsidianCardView")
        XCTAssertNotNil(analyticsVC.vocalKpiCard.blurEffectView, "vocalKpiCard must have blurEffectView from AvsObsidianCardView")
        XCTAssertEqual(analyticsVC.earKpiCard.layer.cornerRadius, AvsTheme.cardCornerRadius)
        XCTAssertEqual(analyticsVC.vocalKpiCard.layer.cornerRadius, AvsTheme.cardCornerRadius)
        
        // Titles and styling
        XCTAssertEqual(analyticsVC.earKpiTitleLabel.text, "PERCEPTUAL ACCURACY")
        XCTAssertEqual(analyticsVC.earKpiTitleLabel.textColor, AvsTheme.textSecondary)
        XCTAssertEqual(analyticsVC.vocalKpiTitleLabel.text, "VOCAL HIT ACCURACY")
        XCTAssertEqual(analyticsVC.vocalKpiTitleLabel.textColor, AvsTheme.textSecondary)
        
        // Big monospaced percentages
        XCTAssertEqual(analyticsVC.earKpiValueLabel.font, UIFont.monospacedSystemFont(ofSize: 26, weight: .heavy))
        XCTAssertEqual(analyticsVC.earKpiValueLabel.textColor, AvsTheme.auralPhosphor)
        XCTAssertEqual(analyticsVC.vocalKpiValueLabel.font, UIFont.monospacedSystemFont(ofSize: 26, weight: .heavy))
        XCTAssertEqual(analyticsVC.vocalKpiValueLabel.textColor, AvsTheme.vocalWarmth)
        
        // Computed values
        let records = testStore.loadDiscrepancyRecords()
        let avgEar = records.map { $0.earAccuracy }.reduce(0, +) / Float(records.count)
        let avgVoc = records.map { $0.vocalAccuracy }.reduce(0, +) / Float(records.count)
        XCTAssertEqual(analyticsVC.earKpiValueLabel.text, String(format: "%.1f%%", avgEar * 100))
        XCTAssertEqual(analyticsVC.vocalKpiValueLabel.text, String(format: "%.1f%%", avgVoc * 100))
    }
    
    // MARK: - 3. Formatted Diagnostic Finding Card
    
    func testAnalytics_diagnosticFindingCard_isObsidianCardView_andRendersComputedTelemetry() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        // Dedicated AvsObsidianCardView
        XCTAssertNotNil(analyticsVC.diagnosticCardView.blurEffectView, "diagnosticCardView must have blurEffectView from AvsObsidianCardView")
        XCTAssertEqual(analyticsVC.diagnosticCardView.layer.cornerRadius, AvsTheme.cardCornerRadius)
        
        // Default baseline records have significant gap (Diminished Triad gap > 28%)
        XCTAssertEqual(analyticsVC.diagnosticTitleLabel.text, "AUDIATION LEAD DETECTED")
        XCTAssertEqual(analyticsVC.diagnosticTitleLabel.textColor, AvsTheme.amberWarning)
        XCTAssertTrue(analyticsVC.diagnosticBodyLabel.text?.contains("Audiation Lead: Ear recognition outperforms vocal reproduction") == true)
        
        // Test Intonation Alert condition
        let intonationRecords = [
            AvsItemDiscrepancyRecord(itemTitle: "Major 3rd (M3)", earAttempts: 20, earCorrect: 19, vocalAttempts: 20, vocalFirstTryHit: 19, averageCentsError: 24.5)
        ]
        if let data = try? JSONEncoder().encode(intonationRecords) {
            try? data.write(to: testStore.telemetryFileURL, options: .atomic)
        }
        analyticsVC.reloadMatrixData()
        
        XCTAssertEqual(analyticsVC.diagnosticTitleLabel.text, "INTONATION ALERT")
        XCTAssertEqual(analyticsVC.diagnosticTitleLabel.textColor, AvsTheme.crimsonAlert)
        XCTAssertTrue(analyticsVC.diagnosticBodyLabel.text?.contains("Intonation Alert: High microtonal drift detected") == true)
        
        // Test Acoustic Equilibrium condition
        let balancedRecords = [
            AvsItemDiscrepancyRecord(itemTitle: "Perfect 5th (P5)", earAttempts: 20, earCorrect: 19, vocalAttempts: 20, vocalFirstTryHit: 19, averageCentsError: 5.0)
        ]
        if let data = try? JSONEncoder().encode(balancedRecords) {
            try? data.write(to: testStore.telemetryFileURL, options: .atomic)
        }
        analyticsVC.reloadMatrixData()
        
        XCTAssertEqual(analyticsVC.diagnosticTitleLabel.text, "ACOUSTIC EQUILIBRIUM")
        XCTAssertEqual(analyticsVC.diagnosticTitleLabel.textColor, AvsTheme.pitchLockEmerald)
        XCTAssertTrue(analyticsVC.diagnosticBodyLabel.text?.contains("Acoustic Equilibrium: Auditory comprehension and vocal reproduction are harmoniously aligned") == true)
    }
    
    // MARK: - 4. Discrepancy Matrix Rows & Status Tags
    
    func testAnalytics_discrepancyMatrix_stylingAndRowComponents() {
        let customRecords = [
            AvsItemDiscrepancyRecord(itemTitle: "Major 3rd (M3)", earAttempts: 20, earCorrect: 19, vocalAttempts: 20, vocalFirstTryHit: 19, averageCentsError: 6.0),
            AvsItemDiscrepancyRecord(itemTitle: "Perfect 4th (P4)", earAttempts: 20, earCorrect: 19, vocalAttempts: 20, vocalFirstTryHit: 12, averageCentsError: 15.0),
            AvsItemDiscrepancyRecord(itemTitle: "Tritone (TT)", earAttempts: 20, earCorrect: 19, vocalAttempts: 20, vocalFirstTryHit: 18, averageCentsError: 25.0)
        ]
        if let data = try? JSONEncoder().encode(customRecords) {
            try? data.write(to: testStore.telemetryFileURL, options: .atomic)
        }
        
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        // Section header
        XCTAssertEqual(analyticsVC.matrixHeaderLabel.text, "EAR VS. VOICE DISCREPANCY MATRIX")
        XCTAssertEqual(analyticsVC.matrixHeaderLabel.font, AvsTheme.subheadlineFont)
        
        XCTAssertEqual(analyticsVC.discrepancyRowViews.count, 3)
        
        // Row 1: Balanced
        let row1 = analyticsVC.discrepancyRowViews[0]
        XCTAssertEqual(row1.statusTagLabel.text, "✓ BALANCED")
        XCTAssertEqual(row1.statusTagLabel.textColor, AvsTheme.pitchLockEmerald)
        XCTAssertEqual(row1.statsLabel.text, "Ear: 95%  |  Sing: 95% (±6c)")
        
        // Row 2: Singing Drift (Significant gap >= 18%)
        let row2 = analyticsVC.discrepancyRowViews[1]
        XCTAssertEqual(row2.statusTagLabel.text, "⚠ SINGING DRIFT")
        XCTAssertEqual(row2.statusTagLabel.textColor, AvsTheme.amberWarning)
        XCTAssertEqual(row2.statsLabel.text, "Ear: 95%  |  Sing: 60% (±15c)")
        
        // Row 3: Needs Drill (Cents error >= 20c)
        let row3 = analyticsVC.discrepancyRowViews[2]
        XCTAssertEqual(row3.statusTagLabel.text, "🚨 NEEDS DRILL")
        XCTAssertEqual(row3.statusTagLabel.textColor, AvsTheme.crimsonAlert)
        XCTAssertEqual(row3.statsLabel.text, "Ear: 95%  |  Sing: 90% (±25c)")
        
        // Styling check for row container
        XCTAssertEqual(row1.layer.cornerRadius, AvsTheme.cornerRadiusMd)
        XCTAssertEqual(row1.layer.borderWidth, 0.5)
        XCTAssertEqual(row1.earProgressBar.backgroundColor, AvsTheme.auralPhosphor)
        XCTAssertEqual(row1.vocalProgressBar.backgroundColor, AvsTheme.vocalWarmth)
    }
    
    // MARK: - 5. 54pt Remediation Primary CTA
    
    func testAnalytics_54ptRemediationCTA_tactilePadStyleAndAction() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        let nav = UINavigationController(rootViewController: analyticsVC)
        _ = analyticsVC.view
        
        // Must be AvsTactilePadButton with primaryWorkout style
        let btn = analyticsVC.remediationButton
        XCTAssertEqual(btn.style, .primaryWorkout)
        XCTAssertEqual(btn.title(for: .normal), "Launch 5-Min Remediation Drill →")
        
        // Height constraint must be exactly 54pt
        let heightConstraint = btn.constraints.first { $0.firstAttribute == .height }
        XCTAssertNotNil(heightConstraint, "remediationButton must define an explicit height constraint")
        XCTAssertEqual(heightConstraint?.constant, 54.0, "remediationButton height constraint must be 54pt")
        
        // Action triggers drill launch targeting weakest item (Diminished Triad (dim))
        btn.sendActions(for: .touchUpInside)
        
        guard let sessionVC = nav.topViewController as? AuralVocalSessionVC else {
            XCTFail("Tapping remediation CTA must push AuralVocalSessionVC")
            return
        }
        XCTAssertEqual(sessionVC.targetItemTitle, "Diminished Triad (dim)")
        _ = sessionVC.view
        XCTAssertEqual(sessionVC.currentDrill.itemTitle, "Diminished Triad (dim)")
        XCTAssertEqual(sessionVC.activeCategory, .chords)
    }
    
    // MARK: - 6. Pure English Localization
    
    func testAnalytics_pureEnglishLocalization_noChineseCharacters() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        var stringsToCheck: [String] = [
            analyticsVC.title ?? "",
            analyticsVC.navigationItem.title ?? "",
            analyticsVC.earKpiTitleLabel.text ?? "",
            analyticsVC.vocalKpiTitleLabel.text ?? "",
            analyticsVC.diagnosticTitleLabel.text ?? "",
            analyticsVC.diagnosticBodyLabel.text ?? "",
            analyticsVC.matrixHeaderLabel.text ?? "",
            analyticsVC.remediationButton.title(for: .normal) ?? ""
        ]
        
        for row in analyticsVC.discrepancyRowViews {
            stringsToCheck.append(row.titleLabel.text ?? "")
            stringsToCheck.append(row.statsLabel.text ?? "")
            stringsToCheck.append(row.statusTagLabel.text ?? "")
        }
        
        for str in stringsToCheck {
            XCTAssertFalse(str.isEmpty, "String should not be empty")
            for scalar in str.unicodeScalars {
                XCTAssertTrue(scalar.value < 0x2E80 || scalar.value > 0x9FFF, "String '\(str)' must contain zero CJK characters")
            }
        }
    }
    
    // MARK: - 7. Cards Stack & Diagnostic Analyzer Unit Tests
    
    func testAnalytics_cardsStack_containsKpiCards_andAnchorsDiagnosticCard() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        XCTAssertEqual(analyticsVC.cardsStack.arrangedSubviews.count, 2)
        XCTAssertTrue(analyticsVC.cardsStack.arrangedSubviews.contains(analyticsVC.earKpiCard))
        XCTAssertTrue(analyticsVC.cardsStack.arrangedSubviews.contains(analyticsVC.vocalKpiCard))
    }
    
    func testAvsAcousticDiagnosticAnalyzer_diagnoseCases() {
        // Case 1: Empty records -> noData
        let emptyReport = AvsAcousticDiagnosticAnalyzer.diagnose(records: [])
        XCTAssertEqual(emptyReport.category, .noData)
        XCTAssertEqual(emptyReport.title, "DIAGNOSTIC TELEMETRY")
        XCTAssertEqual(emptyReport.titleColor, AvsTheme.auralPhosphor)
        XCTAssertEqual(emptyReport.earAccuracyDisplay, "--%")
        XCTAssertEqual(emptyReport.vocalAccuracyDisplay, "--%")
        
        // Case 2: Audiation lead (gap >= 0.18 or avgGap >= 0.15)
        let leadRecords = [
            AvsItemDiscrepancyRecord(itemTitle: "Interval Lead", earAttempts: 20, earCorrect: 19, vocalAttempts: 20, vocalFirstTryHit: 12, averageCentsError: 10.0)
        ]
        let leadReport = AvsAcousticDiagnosticAnalyzer.diagnose(records: leadRecords)
        if case .audiationLead(let gap) = leadReport.category {
            XCTAssertGreaterThanOrEqual(gap, 18)
        } else {
            XCTFail("Expected audiation lead category")
        }
        XCTAssertEqual(leadReport.title, "AUDIATION LEAD DETECTED")
        XCTAssertEqual(leadReport.titleColor, AvsTheme.amberWarning)
        
        // Case 3: Intonation alert (cents >= 20.0)
        let intonationRecords = [
            AvsItemDiscrepancyRecord(itemTitle: "Chord Drift", earAttempts: 20, earCorrect: 19, vocalAttempts: 20, vocalFirstTryHit: 19, averageCentsError: 22.5)
        ]
        let intonationReport = AvsAcousticDiagnosticAnalyzer.diagnose(records: intonationRecords)
        XCTAssertEqual(intonationReport.category, .intonationAlert)
        XCTAssertEqual(intonationReport.title, "INTONATION ALERT")
        XCTAssertEqual(intonationReport.titleColor, AvsTheme.crimsonAlert)
        
        // Case 4: Acoustic equilibrium
        let balancedRecords = [
            AvsItemDiscrepancyRecord(itemTitle: "Balanced P5", earAttempts: 20, earCorrect: 19, vocalAttempts: 20, vocalFirstTryHit: 19, averageCentsError: 5.0)
        ]
        let balancedReport = AvsAcousticDiagnosticAnalyzer.diagnose(records: balancedRecords)
        XCTAssertEqual(balancedReport.category, .acousticEquilibrium)
        XCTAssertEqual(balancedReport.title, "ACOUSTIC EQUILIBRIUM")
        XCTAssertEqual(balancedReport.titleColor, AvsTheme.pitchLockEmerald)
    }
}
