import Foundation

// MARK: - Ear-Voice Discrepancy Record Model
public struct AvsItemDiscrepancyRecord: Codable {
    public let itemTitle: String
    public var earAttempts: Int
    public var earCorrect: Int
    public var vocalAttempts: Int
    public var vocalFirstTryHit: Int
    public var averageCentsError: Float
    
    public init(
        itemTitle: String,
        earAttempts: Int,
        earCorrect: Int,
        vocalAttempts: Int,
        vocalFirstTryHit: Int,
        averageCentsError: Float
    ) {
        self.itemTitle = itemTitle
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
}

// MARK: - Acoustic Persistence Store (App Support JSON Archive)
public final class AvsAcousticPersistenceStore {
    public static let shared = AvsAcousticPersistenceStore()
    
    private let fileManager = FileManager.default
    
    private var appSupportDirectory: URL {
        let url = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        if !fileManager.fileExists(atPath: url.path) {
            try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }
    
    private var profileFileURL: URL {
        return appSupportDirectory.appendingPathComponent("avs_vocal_profile_archive.json")
    }
    
    private var telemetryFileURL: URL {
        return appSupportDirectory.appendingPathComponent("avs_ear_voice_telemetry.json")
    }
    
    public var hasCompletedOnboarding: Bool {
        return fileManager.fileExists(atPath: profileFileURL.path)
    }
    
    public var currentProfile: UserAcousticProfile {
        get {
            guard let data = try? Data(contentsOf: profileFileURL),
                  let profile = try? JSONDecoder().decode(UserAcousticProfile.self, from: data) else {
                return .default
            }
            return profile
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                try? data.write(to: profileFileURL, options: .atomic)
            }
        }
    }
    
    public func loadDiscrepancyRecords() -> [AvsItemDiscrepancyRecord] {
        if let data = try? Data(contentsOf: telemetryFileURL),
           let list = try? JSONDecoder().decode([AvsItemDiscrepancyRecord].self, from: data),
           !list.isEmpty {
            return list
        }
        // English Default Seed Telemetry
        return [
            AvsItemDiscrepancyRecord(itemTitle: "Major 3rd", earAttempts: 24, earCorrect: 23, vocalAttempts: 24, vocalFirstTryHit: 21, averageCentsError: 6.2),
            AvsItemDiscrepancyRecord(itemTitle: "Perfect 4th", earAttempts: 19, earCorrect: 17, vocalAttempts: 19, vocalFirstTryHit: 12, averageCentsError: 17.5),
            AvsItemDiscrepancyRecord(itemTitle: "Perfect 5th", earAttempts: 25, earCorrect: 24, vocalAttempts: 25, vocalFirstTryHit: 23, averageCentsError: 5.0),
            AvsItemDiscrepancyRecord(itemTitle: "Minor Triad", earAttempts: 16, earCorrect: 14, vocalAttempts: 16, vocalFirstTryHit: 11, averageCentsError: 14.3),
            AvsItemDiscrepancyRecord(itemTitle: "Diminished Triad", earAttempts: 14, earCorrect: 12, vocalAttempts: 14, vocalFirstTryHit: 8, averageCentsError: 21.8)
        ]
    }
    
    public func recordCompletedDrill(title: String, earFirstTrySuccess: Bool, vocalFirstTrySuccess: Bool, centsError: Float) {
        var records = loadDiscrepancyRecords()
        if let idx = records.firstIndex(where: { $0.itemTitle == title }) {
            records[idx].earAttempts += 1
            if earFirstTrySuccess { records[idx].earCorrect += 1 }
            records[idx].vocalAttempts += 1
            if vocalFirstTrySuccess { records[idx].vocalFirstTryHit += 1 }
            records[idx].averageCentsError = (records[idx].averageCentsError * 0.75) + (abs(centsError) * 0.25)
        } else {
            records.append(AvsItemDiscrepancyRecord(
                itemTitle: title,
                earAttempts: 1,
                earCorrect: earFirstTrySuccess ? 1 : 0,
                vocalAttempts: 1,
                vocalFirstTryHit: vocalFirstTrySuccess ? 1 : 0,
                averageCentsError: abs(centsError)
            ))
        }
        if let data = try? JSONEncoder().encode(records) {
            try? data.write(to: telemetryFileURL, options: .atomic)
        }
    }
}
