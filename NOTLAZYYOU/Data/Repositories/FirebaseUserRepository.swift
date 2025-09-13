import Foundation
import FirebaseFirestore

class FirebaseUserRepository: UserRepositoryProtocol {
    private let db = Firestore.firestore()
    private let usersCollection = "users"

    func saveUser(_ user: User) async throws {
        do {
            try db.collection(usersCollection).document(user.id).setData(from: user)
        } catch {
            throw UserRepositoryError.saveFailed
        }
    }

    func getUser(id: String) async throws -> User? {
        do {
            let document = try await db.collection(usersCollection).document(id).getDocument()

            guard document.exists else {
                return nil
            }

            let user = try document.data(as: User.self)
            return user
        } catch {
            throw UserRepositoryError.fetchFailed
        }
    }

    func updateUserProfile(_ profile: UserProfile, userId: String) async throws {
        do {
            let userRef = db.collection(usersCollection).document(userId)
            let dailyGoal = calculateDailyCalorieGoal(for: profile)

            try await userRef.updateData([
                "profile": try Firestore.Encoder().encode(profile),
                "dailyCalorieGoal": dailyGoal
            ])
        } catch {
            throw UserRepositoryError.updateFailed
        }
    }

    func calculateDailyCalorieGoal(for profile: UserProfile) -> Int {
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

enum UserRepositoryError: LocalizedError {
    case saveFailed
    case fetchFailed
    case updateFailed

    var errorDescription: String? {
        switch self {
        case .saveFailed:
            return "Failed to save user"
        case .fetchFailed:
            return "Failed to fetch user data"
        case .updateFailed:
            return "Failed to update user"
        }
    }
}
