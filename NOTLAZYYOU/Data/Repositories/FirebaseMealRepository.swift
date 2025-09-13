import Foundation
import FirebaseFirestore

class FirebaseMealRepository: MealRepositoryProtocol {
    private let db = Firestore.firestore()
    private let dailyLogsCollection = "daily_logs"

    func saveDailyLog(_ dailyLog: DailyLog) async throws {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.timeZone = TimeZone.current
        let dateString = dateFormatter.string(from: dailyLog.date)
        let documentId = "\(dailyLog.userId)_\(dateString)"
        
        do {
            try db.collection(dailyLogsCollection).document(documentId).setData(from: dailyLog)
        } catch {
            print("Error saving daily log: \(error.localizedDescription)")
            throw MealRepositoryError.saveFailed
        }
    }

    func getDailyLog(userId: String, date: Date) async throws -> DailyLog? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.timeZone = TimeZone.current
        let dateString = dateFormatter.string(from: date)
        
        // Create a unique document ID based on userId and date
        let documentId = "\(userId)_\(dateString)"

        do {
            let document = try await db.collection(dailyLogsCollection).document(documentId).getDocument()
            
            if document.exists {
                return try document.data(as: DailyLog.self)
            }
            
            return nil
        } catch {
            print("Error fetching daily log: \(error.localizedDescription)")
            throw MealRepositoryError.fetchFailed
        }
    }

    func addMealToLog(meal: Meal, userId: String, date: Date) async throws {
        do {
            // First, try to get existing daily log
            var dailyLog = try await getDailyLog(userId: userId, date: date)

            // If no daily log exists, create a new one
            if dailyLog == nil {
                dailyLog = DailyLog(userId: userId, date: date)
            }

            // Create a new daily log with the added meal (since DailyLog might be immutable)
            var updatedMeals = dailyLog!.meals
            updatedMeals.append(meal)
            
            let updatedDailyLog = DailyLog(
                id: dailyLog!.id,
                userId: dailyLog!.userId,
                date: dailyLog!.date,
                meals: updatedMeals,
                waterIntake: dailyLog!.waterIntake
            )

            // Save the updated daily log
            try await saveDailyLog(updatedDailyLog)
        } catch {
            if error is MealRepositoryError {
                throw error
            }
            print("Error adding meal to log: \(error.localizedDescription)")
            throw MealRepositoryError.saveFailed
        }
    }

    func updateWaterIntake(userId: String, date: Date, amount: Int) async throws {
        do {
            // First, try to get existing daily log
            var dailyLog = try await getDailyLog(userId: userId, date: date)

            // If no daily log exists, create a new one
            if dailyLog == nil {
                dailyLog = DailyLog(userId: userId, date: date)
            }

            // Calculate new water intake
            var newWaterIntake = dailyLog!.waterIntake + amount

            // Ensure water intake doesn't go below 0
            if newWaterIntake < 0 {
                newWaterIntake = 0
            }
            
            // Create updated daily log
            let updatedDailyLog = DailyLog(
                id: dailyLog!.id,
                userId: dailyLog!.userId,
                date: dailyLog!.date,
                meals: dailyLog!.meals,
                waterIntake: newWaterIntake
            )

            // Save the updated daily log
            try await saveDailyLog(updatedDailyLog)
        } catch {
            if error is MealRepositoryError {
                throw error
            }
            print("Error updating water intake: \(error.localizedDescription)")
            throw MealRepositoryError.saveFailed
        }
    }


}

enum MealRepositoryError: LocalizedError {
    case saveFailed
    case fetchFailed
    case deleteFailed

    var errorDescription: String? {
        switch self {
        case .saveFailed:
            return "Failed to save meal data"
        case .fetchFailed:
            return "Failed to fetch meal data"
        case .deleteFailed:
            return "Failed to delete meal data"
        }
    }
}
