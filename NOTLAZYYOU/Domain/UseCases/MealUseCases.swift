import Foundation

class MealUseCases {
    private let mealRepository: MealRepositoryProtocol
    private let aiService: AIServiceProtocol
    
    init(mealRepository: MealRepositoryProtocol, aiService: AIServiceProtocol) {
        self.mealRepository = mealRepository
        self.aiService = aiService
    }
    
    func addMeal(userId: String, description: String, mealType: MealType, date: Date = Date()) async throws -> Meal {
        // Use AI to process nutrition data from description
        let nutrition = try await aiService.processNutritionData(from: description)
        
        // Create meal object
        let meal = Meal(type: mealType, description: description, nutrition: nutrition)
        
        // Add meal to daily log
        try await mealRepository.addMealToLog(meal: meal, userId: userId, date: date)
        
        return meal
    }
    
    func getDailyLog(userId: String, date: Date = Date()) async throws -> DailyLog? {
        return try await mealRepository.getDailyLog(userId: userId, date: date)
    }
    
    func updateWaterIntake(userId: String, amount: Int, date: Date = Date()) async throws -> DailyLog {
        // Use repository method to update water intake
        try await mealRepository.updateWaterIntake(userId: userId, date: date, amount: amount)
        
        // Return the updated daily log
        guard let dailyLog = try await mealRepository.getDailyLog(userId: userId, date: date) else {
            throw MealUseCasesError.dailyLogNotFound
        }
        
        return dailyLog
    }
    
    // Note: Weekly and monthly logs functionality would require additional protocol methods
    // or a separate analytics service to aggregate daily logs
    
    func calculateCalorieProgress(dailyLog: DailyLog, dailyGoal: Int) -> CalorieProgress {
        let consumed = dailyLog.totalCalories
        let remaining = max(0, dailyGoal - consumed)
        let percentage = min(100.0, Double(consumed) / Double(dailyGoal) * 100.0)
        
        return CalorieProgress(
            consumed: consumed,
            goal: dailyGoal,
            remaining: remaining,
            percentage: percentage
        )
    }
    
    func getNutritionBreakdown(dailyLog: DailyLog) -> NutritionBreakdown {
        let totalProtein = dailyLog.meals.reduce(0) { $0 + $1.nutrition.protein }
        let totalCarbs = dailyLog.meals.reduce(0) { $0 + $1.nutrition.carbs }
        let totalFats = dailyLog.meals.reduce(0) { $0 + $1.nutrition.fats }
        let totalFiber = dailyLog.meals.reduce(0) { $0 + ($1.nutrition.fiber ?? 0) }
        let totalSugar = dailyLog.meals.reduce(0) { $0 + ($1.nutrition.sugar ?? 0) }
        
        return NutritionBreakdown(
            protein: totalProtein,
            carbs: totalCarbs,
            fats: totalFats,
            fiber: totalFiber,
            sugar: totalSugar
        )
    }
}

enum MealUseCasesError: LocalizedError {
    case dailyLogNotFound
    case aiProcessingFailed
    case invalidMealData

    var errorDescription: String? {
        switch self {
        case .dailyLogNotFound:
            return "Daily log not found after update"
        case .aiProcessingFailed:
            return "Failed to process meal with AI"
        case .invalidMealData:
            return "Invalid meal data provided"
        }
    }
}
