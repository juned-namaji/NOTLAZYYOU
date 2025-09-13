import Foundation

class DIContainer {
    static let shared = DIContainer()
    
    private init() {}
    
    // MARK: - Repositories
    lazy var userRepository: UserRepositoryProtocol = FirebaseUserRepository()
    
    lazy var authRepository: AuthRepositoryProtocol = FirebaseAuthRepository(
        userRepository: userRepository
    )
    
    lazy var mealRepository: MealRepositoryProtocol = FirebaseMealRepository()
    
    // MARK: - Services
    lazy var aiService: AIServiceProtocol = OpenAIService(
        apiKey: Configuration.openAIAPIKey
    )
    
    // MARK: - Use Cases
    lazy var authUseCases = AuthUseCases(authRepository: authRepository)
    lazy var userUseCases = UserUseCases(userRepository: userRepository)
    lazy var mealUseCases = MealUseCases(mealRepository: mealRepository, aiService: aiService)
}

// Configuration for API keys and settings
struct Configuration {
    static var openAIAPIKey: String {
        // In production, this should come from a secure configuration
        // For now, we'll use a placeholder that needs to be set
        return Bundle.main.object(forInfoDictionaryKey: "OPENAI_API_KEY") as? String ?? ""
    }
}
