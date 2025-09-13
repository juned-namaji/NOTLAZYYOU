import Foundation
import SwiftUI

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var dailyLog: DailyLog?
    @Published var calorieProgress: CalorieProgress?
    @Published var nutritionBreakdown: NutritionBreakdown?
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let mealUseCases: MealUseCases
    private let userUseCases: UserUseCases
    
    init(mealUseCases: MealUseCases, userUseCases: UserUseCases) {
        self.mealUseCases = mealUseCases
        self.userUseCases = userUseCases
    }
    
    func loadDashboardData() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Get current user
            if let userId = getCurrentUserId() {
                currentUser = try await userUseCases.getUser(userId: userId)
                
                // Get today's daily log
                dailyLog = try await mealUseCases.getDailyLog(userId: userId, date: Date())
                
                // Calculate calorie progress
                if let dailyLog = dailyLog, let user = currentUser {
                    calorieProgress = mealUseCases.calculateCalorieProgress(
                        dailyLog: dailyLog,
                        dailyGoal: user.dailyCalorieGoal
                    )
                    
                    // Calculate nutrition breakdown
                    nutritionBreakdown = mealUseCases.calculateNutritionBreakdown(dailyLog: dailyLog)
                }
            }
        } catch {
            errorMessage = "Failed to load dashboard data: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func updateWaterIntake(amount: Int) async {
        guard let userId = getCurrentUserId() else { return }
        
        do {
            try await mealUseCases.updateWaterIntake(userId: userId, date: Date(), amount: amount)
            await loadDashboardData() // Refresh data
        } catch {
            errorMessage = "Failed to update water intake: \(error.localizedDescription)"
        }
    }
    
    func setCurrentUser(_ user: User) {
        self.currentUser = user
    }
    
    private func getCurrentUserId() -> String? {
        return currentUser?.id
    }
}
