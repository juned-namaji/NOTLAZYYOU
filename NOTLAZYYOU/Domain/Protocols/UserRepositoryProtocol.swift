import Foundation

protocol UserRepositoryProtocol {
    func saveUser(_ user: User) async throws
    func getUser(id: String) async throws -> User?
    func updateUserProfile(_ profile: UserProfile, userId: String) async throws
    func calculateDailyCalorieGoal(for profile: UserProfile) -> Int
}
