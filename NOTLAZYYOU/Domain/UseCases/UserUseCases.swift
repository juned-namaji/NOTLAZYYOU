import Foundation

class UserUseCases {
    private let userRepository: UserRepositoryProtocol

    init(userRepository: UserRepositoryProtocol) {
        self.userRepository = userRepository
    }

    func updateUserProfile(_ user: User, profile: UserProfile) async throws -> User {
        var updatedUser = user
        updatedUser.profile = profile

        // Calculate daily calorie goal based on profile
        let calculatedGoal = calculateDailyCalorieGoal(for: profile)
        updatedUser.dailyCalorieGoal = calculatedGoal

        try await userRepository.saveUser(updatedUser)
        return updatedUser
    }

    func updateDailyCalorieGoal(_ user: User, goal: Int) async throws -> User {
        guard goal > 0 && goal <= 5000 else {
            throw UserError.invalidCalorieGoal
        }

        var updatedUser = user
        updatedUser.dailyCalorieGoal = goal

        try await userRepository.saveUser(updatedUser)
        return updatedUser
    }

    func getUser(id: String) async throws -> User? {
        return try await userRepository.getUser(id: id)
    }
    
    private func calculateDailyCalorieGoal(for profile: UserProfile) -> Int {
        // Calculate BMR (Basal Metabolic Rate) using Mifflin-St Jeor Equation
        let bmr: Double

        switch profile.gender {
        case .male:
            bmr = 10 * profile.weight + 6.25 * profile.height - 5 * Double(profile.age) + 5
        case .female:
            bmr = 10 * profile.weight + 6.25 * profile.height - 5 * Double(profile.age) - 161
        case .other:
            // Use average of male and female calculations
            let maleBMR = 10 * profile.weight + 6.25 * profile.height - 5 * Double(profile.age) + 5
            let femaleBMR = 10 * profile.weight + 6.25 * profile.height - 5 * Double(profile.age) - 161
            bmr = (maleBMR + femaleBMR) / 2
        }

        // Apply activity level multiplier
        let activityMultiplier: Double
        switch profile.activityLevel {
        case .sedentary:
            activityMultiplier = 1.2
        case .lightlyActive:
            activityMultiplier = 1.375
        case .moderatelyActive:
            activityMultiplier = 1.55
        case .veryActive:
            activityMultiplier = 1.725
        case .extremelyActive:
            activityMultiplier = 1.9
        }

        let tdee = bmr * activityMultiplier

        // Adjust based on fitness goal
        let adjustedCalories: Double
        switch profile.fitnessGoal {
        case .loseWeight:
            adjustedCalories = tdee - 500 // 500 calorie deficit for fat loss
        case .gainWeight:
            adjustedCalories = tdee + 400 // 400 calorie surplus for muscle gain
        case .getLean:
            adjustedCalories = tdee - 200 // Small deficit for body recomposition
        case .maintainWeight:
            adjustedCalories = tdee // Maintenance calories
        }

        return Int(adjustedCalories.rounded())
    }
}

enum UserError: LocalizedError {
    case invalidCalorieGoal
    case profileIncomplete

    var errorDescription: String? {
        switch self {
        case .invalidCalorieGoal:
            return "Daily calorie goal must be between 1 and 5000 calories"
        case .profileIncomplete:
            return "User profile is incomplete"
        }
    }
}
