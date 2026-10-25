import XCTest
@testable import AuralVocalStudio

final class Ticket02PersistenceStoreTests: XCTestCase {
    private var tempDirectory: URL!
    
    override func setUp() {
        super.setUp()
        tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVSTest_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
    }
    
    override func tearDown() {
        AvsAcousticPersistenceStore.resetSharedForTesting()
        if let tempDirectory = tempDirectory {
            try? FileManager.default.removeItem(at: tempDirectory)
        }
        super.tearDown()
    }
    
    // MARK: - 1. Shared currentProfile reads from and writes to avs_vocal_profile_archive.json
    func testSharedCurrentProfile_readsAndWritesArchiveJson() throws {
        AvsAcousticPersistenceStore.setSharedDirectoryURLForTesting(tempDirectory)
        let store = AvsAcousticPersistenceStore.shared
        
        let expectedFile = tempDirectory.appendingPathComponent("avs_vocal_profile_archive.json")
        XCTAssertFalse(FileManager.default.fileExists(atPath: expectedFile.path), "Archive file should not exist before write")
        
        let initialProfile = store.currentProfile
        XCTAssertEqual(initialProfile, UserAcousticProfile.default, "Should fall back to default profile initially")
        
        let calibratedProfile = UserAcousticProfile(
            lowestMidi: 53,
            highestMidi: 72,
            vocalClassifyName: "Tenor / High Range (F3 - C5)"
        )
        store.currentProfile = calibratedProfile
        
        XCTAssertTrue(FileManager.default.fileExists(atPath: expectedFile.path), "Archive file must exist after write")
        
        // Read back via property
        let readProfile = store.currentProfile
        XCTAssertEqual(readProfile.lowestMidi, 53)
        XCTAssertEqual(readProfile.highestMidi, 72)
        XCTAssertEqual(readProfile.vocalClassifyName, "Tenor / High Range (F3 - C5)")
        XCTAssertEqual(readProfile, calibratedProfile)
        
        // Read back raw disk data
        let diskData = try Data(contentsOf: expectedFile)
        let decodedProfile = try JSONDecoder().decode(UserAcousticProfile.self, from: diskData)
        XCTAssertEqual(decodedProfile, calibratedProfile)
    }
    
    // MARK: - 2. Default Profile Fallback to Baritone (C3 to G4, MIDI 48 to 67)
    func testDefaultProfile_fallsBackToBaritone_whenNoFileExists() {
        let store = AvsAcousticPersistenceStore(directoryURL: tempDirectory)
        
        let profile = store.currentProfile
        XCTAssertEqual(profile.lowestMidi, 48, "Baritone lowest note must be C3 (MIDI 48)")
        XCTAssertEqual(profile.highestMidi, 67, "Baritone highest note must be G4 (MIDI 67)")
        XCTAssertTrue(profile.vocalClassifyName.contains("Baritone"), "Classification name should specify Baritone")
        XCTAssertTrue(profile.vocalClassifyName.contains("C3 - G4"), "Classification name should specify range C3 - G4")
        XCTAssertEqual(profile, UserAcousticProfile.default)
    }
    
    // MARK: - 3. hasCompletedOnboarding flag logic
    func testHasCompletedOnboarding_returnsTrueOnlyWhenProfileArchiveExists() {
        let store = AvsAcousticPersistenceStore(directoryURL: tempDirectory)
        let profileFile = tempDirectory.appendingPathComponent("avs_vocal_profile_archive.json")
        
        XCTAssertFalse(store.hasCompletedOnboarding, "Should be false when profile file does not exist")
        XCTAssertFalse(FileManager.default.fileExists(atPath: profileFile.path))
        
        store.currentProfile = UserAcousticProfile(
            lowestMidi: 45,
            highestMidi: 65,
            vocalClassifyName: "Bass / Low Range (A2 - F4)"
        )
        
        XCTAssertTrue(store.hasCompletedOnboarding, "Should be true once profile archive is saved to disk")
        XCTAssertTrue(FileManager.default.fileExists(atPath: profileFile.path))
        
        // Delete file manually from disk
        try? FileManager.default.removeItem(at: profileFile)
        XCTAssertFalse(store.hasCompletedOnboarding, "Must revert to false if profile archive file is removed")
    }
    
    // MARK: - 4. loadDiscrepancyRecords() baseline telemetry
    func testLoadDiscrepancyRecords_providesEnglishBaselineTelemetry_whenNoFileExists() {
        let store = AvsAcousticPersistenceStore(directoryURL: tempDirectory)
        let telemetryFile = tempDirectory.appendingPathComponent("avs_ear_voice_telemetry.json")
        XCTAssertFalse(FileManager.default.fileExists(atPath: telemetryFile.path))
        
        let records = store.loadDiscrepancyRecords()
        XCTAssertEqual(records.count, 5, "Baseline must contain 5 standard interval/triad records")
        
        let expectedTitles = ["Major 3rd", "Perfect 4th", "Perfect 5th", "Minor Triad", "Diminished Triad"]
        XCTAssertEqual(records.map { $0.itemTitle }, expectedTitles)
        
        guard let m3 = records.first(where: { $0.itemTitle == "Major 3rd" }),
              let p4 = records.first(where: { $0.itemTitle == "Perfect 4th" }),
              let p5 = records.first(where: { $0.itemTitle == "Perfect 5th" }),
              let minorTriad = records.first(where: { $0.itemTitle == "Minor Triad" }),
              let dimTriad = records.first(where: { $0.itemTitle == "Diminished Triad" }) else {
            XCTFail("Missing expected baseline telemetry items")
            return
        }
        
        XCTAssertEqual(m3.earAttempts, 24)
        XCTAssertEqual(m3.earCorrect, 23)
        XCTAssertEqual(m3.vocalAttempts, 24)
        XCTAssertEqual(m3.vocalFirstTryHit, 21)
        XCTAssertEqual(m3.averageCentsError, 6.2, accuracy: 0.001)
        XCTAssertEqual(m3.earAccuracy, 23.0 / 24.0, accuracy: 0.001)
        XCTAssertEqual(m3.vocalAccuracy, 21.0 / 24.0, accuracy: 0.001)
        
        XCTAssertEqual(p4.earAttempts, 19)
        XCTAssertEqual(p4.earCorrect, 17)
        XCTAssertEqual(p4.vocalAttempts, 19)
        XCTAssertEqual(p4.vocalFirstTryHit, 12)
        XCTAssertEqual(p4.averageCentsError, 17.5, accuracy: 0.001)
        
        XCTAssertEqual(p5.earAttempts, 25)
        XCTAssertEqual(p5.earCorrect, 24)
        XCTAssertEqual(p5.vocalAttempts, 25)
        XCTAssertEqual(p5.vocalFirstTryHit, 23)
        XCTAssertEqual(p5.averageCentsError, 5.0, accuracy: 0.001)
        
        XCTAssertEqual(minorTriad.earAttempts, 16)
        XCTAssertEqual(minorTriad.earCorrect, 14)
        XCTAssertEqual(minorTriad.vocalAttempts, 16)
        XCTAssertEqual(minorTriad.vocalFirstTryHit, 11)
        XCTAssertEqual(minorTriad.averageCentsError, 14.3, accuracy: 0.001)
        
        XCTAssertEqual(dimTriad.earAttempts, 14)
        XCTAssertEqual(dimTriad.earCorrect, 12)
        XCTAssertEqual(dimTriad.vocalAttempts, 14)
        XCTAssertEqual(dimTriad.vocalFirstTryHit, 8)
        XCTAssertEqual(dimTriad.averageCentsError, 21.8, accuracy: 0.001)
    }
    
    // MARK: - 5. recordCompletedDrill updates existing drill stats & weighted average cents
    func testRecordCompletedDrill_atomicallyUpdatesExistingDrillStatistics_andRecalculatesWeightedCents() throws {
        let store = AvsAcousticPersistenceStore(directoryURL: tempDirectory)
        let telemetryFile = tempDirectory.appendingPathComponent("avs_ear_voice_telemetry.json")
        
        // Initial state for "Major 3rd":
        // ear: 24/23, vocal: 24/21, avgCents: 6.2
        // Record drill: earSuccess = true, vocalSuccess = false, centsError = -10.0
        // Expected cents: (6.2 * 0.75) + (10.0 * 0.25) = 4.65 + 2.5 = 7.15
        store.recordCompletedDrill(
            title: "Major 3rd",
            earFirstTrySuccess: true,
            vocalFirstTrySuccess: false,
            centsError: -10.0
        )
        
        XCTAssertTrue(FileManager.default.fileExists(atPath: telemetryFile.path), "Telemetry archive must exist after recording drill")
        
        let records = store.loadDiscrepancyRecords()
        guard let updated = records.first(where: { $0.itemTitle == "Major 3rd" }) else {
            XCTFail("Major 3rd record not found")
            return
        }
        
        XCTAssertEqual(updated.earAttempts, 25)
        XCTAssertEqual(updated.earCorrect, 24)
        XCTAssertEqual(updated.vocalAttempts, 25)
        XCTAssertEqual(updated.vocalFirstTryHit, 21) // Did not increment because false
        XCTAssertEqual(updated.averageCentsError, 7.15, accuracy: 0.001)
        
        // Verify disk persistence by reading with another isolated store instance pointing to same directory
        let anotherStore = AvsAcousticPersistenceStore(directoryURL: tempDirectory)
        let diskRecords = anotherStore.loadDiscrepancyRecords()
        let diskRecord = diskRecords.first(where: { $0.itemTitle == "Major 3rd" })
        XCTAssertEqual(diskRecord?.earAttempts, 25)
        XCTAssertEqual(diskRecord?.earCorrect, 24)
        XCTAssertEqual(diskRecord?.vocalAttempts, 25)
        XCTAssertEqual(diskRecord?.vocalFirstTryHit, 21)
        XCTAssertEqual(diskRecord?.averageCentsError ?? 0, 7.15, accuracy: 0.001)
    }
    
    // MARK: - 6. Adding new drill item titles not previously present
    func testRecordCompletedDrill_addNewDrillItem_notPreviouslyPresent() {
        let store = AvsAcousticPersistenceStore(directoryURL: tempDirectory)
        
        let initialRecords = store.loadDiscrepancyRecords()
        XCTAssertFalse(initialRecords.contains(where: { $0.itemTitle == "Minor 2nd" }))
        
        // 1st attempt: success on both ear and voice, centsError = +4.8
        store.recordCompletedDrill(
            title: "Minor 2nd",
            earFirstTrySuccess: true,
            vocalFirstTrySuccess: true,
            centsError: 4.8
        )
        
        var records = store.loadDiscrepancyRecords()
        XCTAssertEqual(records.count, 6, "Total records should expand by 1")
        
        guard let newRecord = records.first(where: { $0.itemTitle == "Minor 2nd" }) else {
            XCTFail("New record 'Minor 2nd' should be present")
            return
        }
        XCTAssertEqual(newRecord.earAttempts, 1)
        XCTAssertEqual(newRecord.earCorrect, 1)
        XCTAssertEqual(newRecord.vocalAttempts, 1)
        XCTAssertEqual(newRecord.vocalFirstTryHit, 1)
        XCTAssertEqual(newRecord.averageCentsError, 4.8, accuracy: 0.001)
        XCTAssertEqual(newRecord.earAccuracy, 1.0, accuracy: 0.001)
        XCTAssertEqual(newRecord.vocalAccuracy, 1.0, accuracy: 0.001)
        
        // 2nd attempt: ear fail, vocal success, centsError = -2.0
        // Expected cents: (4.8 * 0.75) + (2.0 * 0.25) = 3.6 + 0.5 = 4.1
        store.recordCompletedDrill(
            title: "Minor 2nd",
            earFirstTrySuccess: false,
            vocalFirstTrySuccess: true,
            centsError: -2.0
        )
        
        records = store.loadDiscrepancyRecords()
        guard let secondAttemptRecord = records.first(where: { $0.itemTitle == "Minor 2nd" }) else {
            XCTFail("Record should still exist")
            return
        }
        XCTAssertEqual(secondAttemptRecord.earAttempts, 2)
        XCTAssertEqual(secondAttemptRecord.earCorrect, 1)
        XCTAssertEqual(secondAttemptRecord.vocalAttempts, 2)
        XCTAssertEqual(secondAttemptRecord.vocalFirstTryHit, 2)
        XCTAssertEqual(secondAttemptRecord.averageCentsError, 4.1, accuracy: 0.001)
        XCTAssertEqual(secondAttemptRecord.earAccuracy, 0.5, accuracy: 0.001)
        XCTAssertEqual(secondAttemptRecord.vocalAccuracy, 1.0, accuracy: 0.001)
    }
    
    // MARK: - 7. Corrupted files resilience
    func testCorruptedFiles_gracefullyFallBack() throws {
        let store = AvsAcousticPersistenceStore(directoryURL: tempDirectory)
        let profileFile = tempDirectory.appendingPathComponent("avs_vocal_profile_archive.json")
        let telemetryFile = tempDirectory.appendingPathComponent("avs_ear_voice_telemetry.json")
        
        // Write invalid data
        try "Corrupted invalid JSON content".data(using: .utf8)!.write(to: profileFile)
        try "{ bad json [".data(using: .utf8)!.write(to: telemetryFile)
        
        // Must not crash, should fall back
        let fallbackProfile = store.currentProfile
        XCTAssertEqual(fallbackProfile, UserAcousticProfile.default)
        
        let fallbackTelemetry = store.loadDiscrepancyRecords()
        XCTAssertEqual(fallbackTelemetry.count, 5)
        XCTAssertEqual(fallbackTelemetry.first?.itemTitle, "Major 3rd")
    }
    
    // MARK: - 8. resetAllData removes files
    func testResetAllData_cleansUpDiskFiles() {
        let store = AvsAcousticPersistenceStore(directoryURL: tempDirectory)
        
        store.currentProfile = UserAcousticProfile(lowestMidi: 50, highestMidi: 70, vocalClassifyName: "Custom")
        store.recordCompletedDrill(title: "Octave", earFirstTrySuccess: true, vocalFirstTrySuccess: true, centsError: 0.0)
        
        XCTAssertTrue(store.hasCompletedOnboarding)
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.profileFileURL.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.telemetryFileURL.path))
        
        store.resetAllData()
        
        XCTAssertFalse(store.hasCompletedOnboarding)
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.profileFileURL.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.telemetryFileURL.path))
    }
    
    // MARK: - 9. Thread Safety / Concurrency
    func testConcurrentRecordCompletedDrill_isThreadSafe() {
        let store = AvsAcousticPersistenceStore(directoryURL: tempDirectory)
        let iterations = 50
        
        DispatchQueue.concurrentPerform(iterations: iterations) { i in
            let title = (i % 2 == 0) ? "Major 3rd" : "Parallel Drill Item \(i % 5)"
            store.recordCompletedDrill(
                title: title,
                earFirstTrySuccess: (i % 3 != 0),
                vocalFirstTrySuccess: (i % 2 == 0),
                centsError: Float(i % 10)
            )
        }
        
        let records = store.loadDiscrepancyRecords()
        XCTAssertGreaterThanOrEqual(records.count, 5)
        // Ensure no data corruption and valid numbers
        for r in records {
            XCTAssertGreaterThanOrEqual(r.earAttempts, 0)
            XCTAssertGreaterThanOrEqual(r.vocalAttempts, 0)
            XCTAssertFalse(r.averageCentsError.isNaN)
        }
    }
}
