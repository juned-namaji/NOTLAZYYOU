import Foundation
import SwiftUI

@MainActor
class MealLogViewModel: ObservableObject {
    @Published var mealDescription = ""
    @Published var selectedMealType: MealType = .breakfast
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var extractedNutrition: Nutrition?
    
    private let mealUseCases: MealUseCases
    
    init(mealUseCases: MealUseCases) {
        self.mealUseCases = mealUseCases
    }
    
    func logMeal() async {
        guard !mealDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Please enter a meal description"
            return
        }
        
        guard let userId = getCurrentUserId() else {
            errorMessage = "User not found"
            return
        }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        do {
            let meal = try await mealUseCases.addMeal(
                userId: userId,
                description: mealDescription,
                mealType: selectedMealType,
                date: Date()
            )
            
            extractedNutrition = meal.nutrition
            successMessage = "Meal logged successfully! 🎉"
            
            // Clear form after successful logging
            mealDescription = ""
            selectedMealType = .breakfast
            
        } catch {
            errorMessage = "Failed to log meal: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }
    
    func setCurrentUserId(_ userId: String) {
        self.currentUserId = userId
    }
    
    private var currentUserId: String?
    
    private func getCurrentUserId() -> String? {
        return currentUserId
    }
    
    // Helper method to get meal type emoji
    func getMealTypeEmoji() -> String {
        switch selectedMealType {
        case .breakfast: return "☀️"
        case .lunch: return "🥗"
        case .snacks: return "🫐"
        case .dinner: return "🌙"
        case .extras: return "🍪"
        }
    }
}
