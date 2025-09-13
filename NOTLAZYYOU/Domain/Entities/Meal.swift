import Foundation

struct DailyLog: Codable, Identifiable {
    let id: String
    let userId: String
    let date: Date
    var meals: [Meal]
    var waterIntake: Int // in ml
    var totalCalories: Int {
        meals.reduce(0) { $0 + $1.nutrition.calories }
    }
    
    init(userId: String, date: Date = Date()) {
        self.id = UUID().uuidString
        self.userId = userId
        self.date = date
        self.meals = []
        self.waterIntake = 0
    }
}

struct Meal: Codable, Identifiable {
    let id: String
    let type: MealType
    let description: String
    let nutrition: Nutrition
    let timestamp: Date
    
    init(type: MealType, description: String, nutrition: Nutrition) {
        self.id = UUID().uuidString
        self.type = type
        self.description = description
        self.nutrition = nutrition
        self.timestamp = Date()
    }
}

enum MealType: String, CaseIterable, Codable {
    case breakfast = "breakfast"
    case lunch = "lunch"
    case snacks = "snacks"
    case dinner = "dinner"
    case extras = "extras"
    
    var displayName: String {
        switch self {
        case .breakfast: return "☀️ Morning Fuel"
        case .lunch: return "🥗 Power Lunch"
        case .snacks: return "🫐 Snack Attack"
        case .dinner: return "🌙 Dinner Time"
        case .extras: return "🍪 Midnight Munchies"
        }
    }
    
    var emoji: String {
        switch self {
        case .breakfast: return "☀️"
        case .lunch: return "🥗"
        case .snacks: return "🫐"
        case .dinner: return "🌙"
        case .extras: return "🍪"
        }
    }
}

struct Nutrition: Codable {
    let calories: Int
    let protein: Double // in grams
    let carbs: Double // in grams
    let fats: Double // in grams
    let fiber: Double? // in grams
    let sugar: Double? // in grams
    
    init(calories: Int, protein: Double, carbs: Double, fats: Double, fiber: Double? = nil, sugar: Double? = nil) {
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fats = fats
        self.fiber = fiber
        self.sugar = sugar
    }
}
