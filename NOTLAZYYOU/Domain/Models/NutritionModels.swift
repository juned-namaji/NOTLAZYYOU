import Foundation

// MARK: - Calorie Progress Model
struct CalorieProgress {
    let consumed: Int
    let goal: Int
    let remaining: Int
    let percentage: Double
    
    var status: CalorieStatus {
        if percentage <= 50 {
            return .onTrack
        } else if percentage <= 85 {
            return .almostThere
        } else if percentage <= 100 {
            return .goalReached
        } else {
            return .overGoal
        }
    }
}

enum CalorieStatus {
    case onTrack
    case almostThere
    case goalReached
    case overGoal
    
    var message: String {
        switch self {
        case .onTrack: return "Keep it up! 💪"
        case .almostThere: return "Almost there! 🔥"
        case .goalReached: return "Goal smashed! 🎉"
        case .overGoal: return "Chill mode activated 😅"
        }
    }
    
    var color: String {
        switch self {
        case .onTrack: return "green"
        case .almostThere: return "orange"
        case .goalReached: return "blue"
        case .overGoal: return "red"
        }
    }
}

// MARK: - Nutrition Breakdown Model
struct NutritionBreakdown {
    let protein: Double
    let carbs: Double
    let fats: Double
    let fiber: Double
    let sugar: Double
    
    var totalMacros: Double {
        return protein + carbs + fats
    }
    
    var proteinPercentage: Double {
        guard totalMacros > 0 else { return 0 }
        return (protein / totalMacros) * 100
    }
    
    var carbsPercentage: Double {
        guard totalMacros > 0 else { return 0 }
        return (carbs / totalMacros) * 100
    }
    
    var fatsPercentage: Double {
        guard totalMacros > 0 else { return 0 }
        return (fats / totalMacros) * 100
    }
}

// MARK: - Water Intake Model
struct WaterIntake {
    let amount: Int // in ml
    let goal: Int // in ml (default 2000ml)
    
    var percentage: Double {
        return min(100.0, Double(amount) / Double(goal) * 100.0)
    }
    
    var remaining: Int {
        return max(0, goal - amount)
    }
    
    var status: WaterStatus {
        if percentage >= 100 {
            return .hydrated
        } else if percentage >= 75 {
            return .almostThere
        } else if percentage >= 50 {
            return .halfway
        } else {
            return .needsWater
        }
    }
}

enum WaterStatus {
    case hydrated
    case almostThere
    case halfway
    case needsWater
    
    var message: String {
        switch self {
        case .hydrated: return "Hydration hero! 💧"
        case .almostThere: return "Almost hydrated! 🌊"
        case .halfway: return "Halfway there! 💦"
        case .needsWater: return "Time to hydrate! 🚰"
        }
    }
    
    var emoji: String {
        switch self {
        case .hydrated: return "💧"
        case .almostThere: return "🌊"
        case .halfway: return "💦"
        case .needsWater: return "🚰"
        }
    }
}
