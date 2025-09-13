import Foundation

struct User: Codable, Identifiable {
    let id: String
    let email: String
    var profile: UserProfile?
    var dailyCalorieGoal: Int?
    var createdAt: Date
    
    var isProfileComplete: Bool {
        return profile != nil && dailyCalorieGoal != nil
    }
}

struct UserProfile: Codable {
    let age: Int
    let gender: Gender
    let weight: Double // in kg
    let height: Double // in cm
    let activityLevel: ActivityLevel
    let fitnessGoal: FitnessGoal
    
    enum Gender: String, CaseIterable, Codable {
        case male = "male"
        case female = "female"
        case other = "other"
        
        var displayName: String {
            switch self {
            case .male: return "Male"
            case .female: return "Female"
            case .other: return "Other"
            }
        }
    }
    
    enum ActivityLevel: String, CaseIterable, Codable {
        case sedentary = "sedentary"
        case lightlyActive = "lightly_active"
        case moderatelyActive = "moderately_active"
        case veryActive = "very_active"
        case extremelyActive = "extremely_active"
        
        var displayName: String {
            switch self {
            case .sedentary: return "Couch Potato 🛋️"
            case .lightlyActive: return "Light Mover 🚶"
            case .moderatelyActive: return "Regular Gym-goer 💪"
            case .veryActive: return "Fitness Enthusiast 🏃"
            case .extremelyActive: return "Gym Rat 🔥"
            }
        }
        
        var multiplier: Double {
            switch self {
            case .sedentary: return 1.2
            case .lightlyActive: return 1.375
            case .moderatelyActive: return 1.55
            case .veryActive: return 1.725
            case .extremelyActive: return 1.9
            }
        }
    }
    
    enum FitnessGoal: String, CaseIterable, Codable {
        case loseWeight = "lose_weight"
        case gainWeight = "gain_weight"
        case getLean = "get_lean"
        case maintainWeight = "maintain_weight"
        
        var displayName: String {
            switch self {
            case .loseWeight: return "Lose Weight (Fat) 📉"
            case .gainWeight: return "Gain Weight (Muscle) 💪"
            case .getLean: return "Get Lean (Recomp) 🔥"
            case .maintainWeight: return "Maintain Weight ⚖️"
            }
        }
        
        var calorieAdjustment: Int {
            switch self {
            case .loseWeight: return -500 // 500 calorie deficit for fat loss
            case .gainWeight: return 400 // 400 calorie surplus for muscle gain
            case .getLean: return -200 // Small deficit for body recomposition
            case .maintainWeight: return 0 // Maintenance calories
            }
        }
        
        var description: String {
            switch self {
            case .loseWeight: return "Focus on losing body fat while preserving muscle"
            case .gainWeight: return "Build muscle mass with controlled weight gain"
            case .getLean: return "Lose fat while maintaining/gaining muscle (body recomposition)"
            case .maintainWeight: return "Maintain current weight and body composition"
            }
        }
    }
}
