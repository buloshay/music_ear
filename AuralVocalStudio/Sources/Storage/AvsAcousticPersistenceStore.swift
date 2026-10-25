import Foundation

// MARK: - Ear-Voice Discrepancy Record Model
public struct AvsItemDiscrepancyRecord: Codable, Equatable {
    public let itemTitle: String
    public var category: DrillCategory?
    public var earAttempts: Int
    public var earCorrect: Int
    public var vocalAttempts: Int
    public var vocalFirstTryHit: Int
    public var averageCentsError: Float
    
    public init(
        itemTitle: String,
        category: DrillCategory? = nil,
        earAttempts: Int,
        earCorrect: Int,
        vocalAttempts: Int,
        vocalFirstTryHit: Int,
        averageCentsError: Float
    ) {
        self.itemTitle = itemTitle
        self.category = category
        self.earAttempts = earAttempts
        self.earCorrect = earCorrect
        self.vocalAttempts = vocalAttempts
        self.vocalFirstTryHit = vocalFirstTryHit
        self.averageCentsError = averageCentsError
    }
    
    public var earAccuracy: Float {
        return earAttempts > 0 ? Float(earCorrect) / Float(earAttempts) : 0.85
    }
    
    public var vocalAccuracy: Float {
        return vocalAttempts > 0 ? Float(vocalFirstTryHit) / Float(vocalAttempts) : 0.72
    }
    
    public var isDiscrepancySignificant: Bool {
        return (earAccuracy - vocalAccuracy) >= 0.18
    }
    
    public var discrepancyGap: Double {
        return Double(earAccuracy - vocalAccuracy)
    }
    
    public var resolvedCategory: DrillCategory {
        if let category = category { return category }
        if itemTitle.contains("Triad") || itemTitle.contains("Chord") || itemTitle.contains("dim") {
            return .chords
        } else if itemTitle.contains("Note") || itemTitle.contains("Degree") {
            return .notes
        } else if itemTitle.contains("Melody") {
            return .melody
        } else {
            return .intervals
        }
    }
}

// MARK: - Acoustic Persistence Store (App Support JSON Archive)
public final class AvsAcousticPersistenceStore {
    public static let shared = AvsAcousticPersistenceStore()
    
    private let fileManager: FileManager
    private let customDirectoryURL: URL?
    private let isolationLock = NSLock()
    
    public init(directoryURL: URL? = nil, fileManager: FileManager = .default) {
        self.customDirectoryURL = directoryURL
        self.fileManager = fileManager
    }
    
    public var activeDirectoryURL: URL {
        if let custom = customDirectoryURL {
            createDirectoryIfNeeded(at: custom)
            return custom
        }
        let url = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        createDirectoryIfNeeded(at: url)
        return url
    }
    
    private func createDirectoryIfNeeded(at url: URL) {
        if !fileManager.fileExists(atPath: url.path) {
            try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        }
    }
    
    public var profileFileURL: URL {
        return activeDirectoryURL.appendingPathComponent("avs_vocal_profile_archive.json")
    }
    
    public var telemetryFileURL: URL {
        return activeDirectoryURL.appendingPathComponent("avs_ear_voice_telemetry.json")
    }
    
    public var hasCompletedOnboarding: Bool {
        isolationLock.lock()
        defer { isolationLock.unlock() }
        return fileManager.fileExists(atPath: profileFileURL.path)
    }
    
    public var currentProfile: UserAcousticProfile {
        get {
            isolationLock.lock()
            defer { isolationLock.unlock() }
            guard let data = try? Data(contentsOf: profileFileURL),
                  let profile = try? JSONDecoder().decode(UserAcousticProfile.self, from: data) else {
                return .default
            }
            return profile
        }
        set {
            isolationLock.lock()
            defer { isolationLock.unlock() }
            createDirectoryIfNeeded(at: activeDirectoryURL)
            if let data = try? JSONEncoder().encode(newValue) {
                try? data.write(to: profileFileURL, options: .atomic)
            }
        }
    }
    
    public static var defaultBaselineTelemetry: [AvsItemDiscrepancyRecord] {
        return [
            AvsItemDiscrepancyRecord(itemTitle: "Major 3rd (M3)", category: .intervals, earAttempts: 24, earCorrect: 23, vocalAttempts: 24, vocalFirstTryHit: 21, averageCentsError: 6.2),
            AvsItemDiscrepancyRecord(itemTitle: "Perfect 4th (P4)", category: .intervals, earAttempts: 19, earCorrect: 17, vocalAttempts: 19, vocalFirstTryHit: 12, averageCentsError: 17.5),
            AvsItemDiscrepancyRecord(itemTitle: "Perfect 5th (P5)", category: .intervals, earAttempts: 25, earCorrect: 24, vocalAttempts: 25, vocalFirstTryHit: 23, averageCentsError: 5.0),
            AvsItemDiscrepancyRecord(itemTitle: "Minor Triad (m)", category: .chords, earAttempts: 16, earCorrect: 14, vocalAttempts: 16, vocalFirstTryHit: 11, averageCentsError: 14.3),
            AvsItemDiscrepancyRecord(itemTitle: "Diminished Triad (dim)", category: .chords, earAttempts: 14, earCorrect: 12, vocalAttempts: 14, vocalFirstTryHit: 8, averageCentsError: 21.8)
        ]
    }
    
    public func loadDiscrepancyRecords() -> [AvsItemDiscrepancyRecord] {
        isolationLock.lock()
        defer { isolationLock.unlock() }
        return loadDiscrepancyRecordsUnlocked()
    }
    
    private func loadDiscrepancyRecordsUnlocked() -> [AvsItemDiscrepancyRecord] {
        if let data = try? Data(contentsOf: telemetryFileURL),
           let list = try? JSONDecoder().decode([AvsItemDiscrepancyRecord].self, from: data),
           !list.isEmpty {
            return list
        }
        return Self.defaultBaselineTelemetry
    }
    
    public func recordCompletedDrill(
        title: String,
        category: DrillCategory? = nil,
        earFirstTrySuccess: Bool,
        vocalFirstTrySuccess: Bool,
        centsError: Float
    ) {
        isolationLock.lock()
        defer { isolationLock.unlock() }
        
        var records = loadDiscrepancyRecordsUnlocked()
        
        if let idx = records.firstIndex(where: { $0.itemTitle == title }) {
            if let cat = category {
                records[idx].category = cat
            }
            records[idx].earAttempts += 1
            if earFirstTrySuccess { records[idx].earCorrect += 1 }
            records[idx].vocalAttempts += 1
            if vocalFirstTrySuccess { records[idx].vocalFirstTryHit += 1 }
            records[idx].averageCentsError = (records[idx].averageCentsError * 0.75) + (abs(centsError) * 0.25)
        } else {
            records.append(AvsItemDiscrepancyRecord(
                itemTitle: title,
                category: category,
                earAttempts: 1,
                earCorrect: earFirstTrySuccess ? 1 : 0,
                vocalAttempts: 1,
                vocalFirstTryHit: vocalFirstTrySuccess ? 1 : 0,
                averageCentsError: abs(centsError)
            ))
        }
        createDirectoryIfNeeded(at: activeDirectoryURL)
        if let data = try? JSONEncoder().encode(records) {
            try? data.write(to: telemetryFileURL, options: .atomic)
        }
    }
    
    public func resetAllData() {
        isolationLock.lock()
        defer { isolationLock.unlock() }
        try? fileManager.removeItem(at: profileFileURL)
        try? fileManager.removeItem(at: telemetryFileURL)
    }
}
