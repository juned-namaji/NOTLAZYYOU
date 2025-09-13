import Foundation

protocol MealRepositoryProtocol {
    func saveDailyLog(_ dailyLog: DailyLog) async throws
    func getDailyLog(userId: String, date: Date) async throws -> DailyLog?
    func addMealToLog(meal: Meal, userId: String, date: Date) async throws
    func updateWaterIntake(userId: String, date: Date, amount: Int) async throws
}
