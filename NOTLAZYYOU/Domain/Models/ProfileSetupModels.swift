import Foundation

// MARK: - Profile Setup Step
enum ProfileSetupStep: Int, CaseIterable {
    case personalInfo = 0
    case fitnessGoals = 1
    case summary = 2
    
    var title: String {
        switch self {
        case .personalInfo: return "Personal Information"
        case .fitnessGoals: return "Fitness Goals"
        case .summary: return "Summary"
        }
    }
    
    var subtitle: String {
        switch self {
        case .personalInfo: return "Tell us about yourself"
        case .fitnessGoals: return "What's your fitness goal?"
        case .summary: return "Review your profile"
        }
    }
    
    var icon: String {
        switch self {
        case .personalInfo: return "person.circle.fill"
        case .fitnessGoals: return "target"
        case .summary: return "checkmark.circle.fill"
        }
    }
}

// MARK: - Gender
enum Gender: String, CaseIterable {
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
    
    var icon: String {
        return "person.fill"
    }
}

// MARK: - Activity Level
enum ActivityLevel: String, CaseIterable {
    case sedentary = "sedentary"
    case light = "light"
    case moderate = "moderate"
    case active = "active"
    case veryActive = "very_active"
    
    var displayName: String {
        switch self {
        case .sedentary: return "Sedentary (little/no exercise)"
        case .light: return "Light (light exercise 1-3 days/week)"
        case .moderate: return "Moderate (moderate exercise 3-5 days/week)"
        case .active: return "Active (hard exercise 6-7 days/week)"
        case .veryActive: return "Very Active (very hard exercise, physical job)"
        }
    }
    
    var shortDisplayName: String {
        switch self {
        case .sedentary: return "Sedentary"
        case .light: return "Light"
        case .moderate: return "Moderate"
        case .active: return "Active"
        case .veryActive: return "Very Active"
        }
    }
    
    var multiplier: Double {
        switch self {
        case .sedentary: return 1.2
        case .light: return 1.375
        case .moderate: return 1.55
        case .active: return 1.725
        case .veryActive: return 1.9
        }
    }
    
    var icon: String {
        return "figure.run"
    }
    
    var description: String {
        switch self {
        case .sedentary:
            return "Desk job with little to no exercise"
        case .light:
            return "Light exercise or sports 1-3 days per week"
        case .moderate:
            return "Moderate exercise or sports 3-5 days per week"
        case .active:
            return "Hard exercise or sports 6-7 days per week"
        case .veryActive:
            return "Very hard exercise, physical job, or training twice a day"
        }
    }
}

// MARK: - Profile Setup Errors
enum ProfileSetupError: LocalizedError {
    case invalidPersonalInfo
    case calculationFailed
    case saveFailed
    case missingRequiredFields
    case invalidAge
    case invalidHeight
    case invalidWeight
    
    var errorDescription: String? {
        switch self {
        case .invalidPersonalInfo:
            return "Please fill in all personal information fields"
        case .calculationFailed:
            return "Failed to calculate calorie goal"
        case .saveFailed:
            return "Failed to save profile"
        case .missingRequiredFields:
            return "Please complete all required fields"
        case .invalidAge:
            return "Please enter a valid age between 13 and 120"
        case .invalidHeight:
            return "Please enter a valid height between 100 and 250 cm"
        case .invalidWeight:
            return "Please enter a valid weight between 30 and 300 kg"
        }
    }
}

// MARK: - Fitness Goal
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
    
    var icon: String {
        switch self {
        case .loseWeight: return "minus.circle.fill"
        case .gainWeight: return "plus.circle.fill"
        case .getLean: return "flame.fill"
        case .maintainWeight: return "equal.circle.fill"
        }
    }
}

// MARK: - Calorie Calculator
struct CalorieCalculator {
    static func calculateBMR(
        age: Int,
        height: Double,
        weight: Double,
        gender: Gender
    ) -> Double {
        switch gender {
        case .male:
            return 10 * weight + 6.25 * height - 5 * Double(age) + 5
        case .female:
            return 10 * weight + 6.25 * height - 5 * Double(age) - 161
        case .other:
            // Use average of male and female formulas
            let maleBmr = 10 * weight + 6.25 * height - 5 * Double(age) + 5
            let femaleBmr = 10 * weight + 6.25 * height - 5 * Double(age) - 161
            return (maleBmr + femaleBmr) / 2
        }
    }
    
    static func calculateTDEE(bmr: Double, activityLevel: ActivityLevel) -> Double {
        return bmr * activityLevel.multiplier
    }
    
    static func calculateDailyCalorieGoal(
        age: Int,
        height: Double,
        weight: Double,
        gender: Gender,
        activityLevel: ActivityLevel,
        fitnessGoal: FitnessGoal
    ) -> Int {
        let bmr = calculateBMR(age: age, height: height, weight: weight, gender: gender)
        let tdee = calculateTDEE(bmr: bmr, activityLevel: activityLevel)
        let adjustedCalories = tdee + Double(fitnessGoal.calorieAdjustment)
        return Int(adjustedCalories.rounded())
    }
}

// MARK: - Form Validation
struct ProfileFormValidator {
    static func validateName(_ name: String) -> Bool {
        return !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    static func validateAge(_ ageString: String) -> (isValid: Bool, age: Int?) {
        guard let age = Int(ageString), age >= 13, age <= 120 else {
            return (false, nil)
        }
        return (true, age)
    }
    
    static func validateHeight(_ heightString: String) -> (isValid: Bool, height: Double?) {
        guard let height = Double(heightString), height >= 100, height <= 250 else {
            return (false, nil)
        }
        return (true, height)
    }
    
    static func validateWeight(_ weightString: String) -> (isValid: Bool, weight: Double?) {
        guard let weight = Double(weightString), weight >= 30, weight <= 300 else {
            return (false, nil)
        }
        return (true, weight)
    }
    
    static func validatePersonalInfo(
        name: String,
        age: String,
        height: String,
        weight: String
    ) -> ProfileSetupError? {
        guard validateName(name) else {
            return .missingRequiredFields
        }
        
        let ageValidation = validateAge(age)
        guard ageValidation.isValid else {
            return .invalidAge
        }
        
        let heightValidation = validateHeight(height)
        guard heightValidation.isValid else {
            return .invalidHeight
        }
        
        let weightValidation = validateWeight(weight)
        guard weightValidation.isValid else {
            return .invalidWeight
        }
        
        return nil
    }
}
