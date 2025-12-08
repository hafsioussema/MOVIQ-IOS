import Foundation

struct DailyLimitStatus: Codable {
    let spinsUsed: Int
    let spinsRemaining: Int
    let dailyLimit: Int
    let bonusSpins: Int
    let consecutiveDays: Int
    let canSpin: Bool
    let nextResetTime: Date
    let claimedDailyBonus: Bool
    let unlockedRewards: [String]

    enum CodingKeys: String, CodingKey {
        case spinsUsed
        case spinsRemaining
        case dailyLimit
        case bonusSpins
        case consecutiveDays
        case canSpin
        case nextResetTime
        case claimedDailyBonus
        case unlockedRewards
    }
    
    // Standard initializer for manual construction
    init(
        spinsUsed: Int,
        spinsRemaining: Int,
        dailyLimit: Int,
        bonusSpins: Int,
        consecutiveDays: Int,
        canSpin: Bool,
        nextResetTime: Date,
        claimedDailyBonus: Bool,
        unlockedRewards: [String]
    ) {
        self.spinsUsed = spinsUsed
        self.spinsRemaining = spinsRemaining
        self.dailyLimit = dailyLimit
        self.bonusSpins = bonusSpins
        self.consecutiveDays = consecutiveDays
        self.canSpin = canSpin
        self.nextResetTime = nextResetTime
        self.claimedDailyBonus = claimedDailyBonus
        self.unlockedRewards = unlockedRewards
    }
    
    // Codable initializer for decoding from API
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        spinsUsed = try container.decode(Int.self, forKey: .spinsUsed)
        spinsRemaining = try container.decode(Int.self, forKey: .spinsRemaining)
        dailyLimit = try container.decode(Int.self, forKey: .dailyLimit)
        bonusSpins = try container.decode(Int.self, forKey: .bonusSpins)
        consecutiveDays = try container.decode(Int.self, forKey: .consecutiveDays)
        canSpin = try container.decode(Bool.self, forKey: .canSpin)
        claimedDailyBonus = try container.decode(Bool.self, forKey: .claimedDailyBonus)
        unlockedRewards = try container.decode([String].self, forKey: .unlockedRewards)
        
        // Decode nextResetTime as ISO 8601 string
        let dateString = try container.decode(String.self, forKey: .nextResetTime)
        let formatter = ISO8601DateFormatter()
        
        // Try with fractional seconds first
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: dateString) {
            nextResetTime = date
        } else {
            // Fallback without fractional seconds
            formatter.formatOptions = [.withInternetDateTime]
            if let date = formatter.date(from: dateString) {
                nextResetTime = date
            } else {
                // Last resort fallback
                print("⚠️ Failed to parse nextResetTime: \(dateString)")
                nextResetTime = Date()
            }
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(spinsUsed, forKey: .spinsUsed)
        try container.encode(spinsRemaining, forKey: .spinsRemaining)
        try container.encode(dailyLimit, forKey: .dailyLimit)
        try container.encode(bonusSpins, forKey: .bonusSpins)
        try container.encode(consecutiveDays, forKey: .consecutiveDays)
        try container.encode(canSpin, forKey: .canSpin)
        try container.encode(claimedDailyBonus, forKey: .claimedDailyBonus)
        try container.encode(unlockedRewards, forKey: .unlockedRewards)
        
        // Encode nextResetTime as ISO 8601 string
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let dateString = formatter.string(from: nextResetTime)
        try container.encode(dateString, forKey: .nextResetTime)
    }
}

struct ClaimDailyBonusResponse: Codable {
    let success: Bool
    let bonusSpinsAwarded: Int
    let newSpinsRemaining: Int
    let message: String
}

struct WeeklyStatsResponse: Codable {
    let daysActive: Int
    let totalSpinsUsed: Int
    let dailyBreakdown: [DailyBreakdown]

    struct DailyBreakdown: Codable {
        let day: String
        let spinsUsed: Int
        let bonusUnlocked: Bool
    }
}
