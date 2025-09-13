import Foundation

protocol AIServiceProtocol {
    func processNutritionData(from description: String) async throws -> Nutrition
}
