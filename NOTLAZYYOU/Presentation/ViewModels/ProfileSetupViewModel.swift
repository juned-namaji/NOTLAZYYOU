import Foundation
import Combine

@MainActor
class ProfileSetupViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var currentStep: ProfileSetupStep = .personalInfo
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Personal Info
    @Published var name = ""
    @Published var age = ""
    @Published var height = ""
    @Published var weight = ""
    @Published var gender: Gender = .male
    
    // Fitness Goals
    @Published var fitnessGoal: FitnessGoal = .maintainWeight
    @Published var activityLevel: ActivityLevel = .moderate
    
    // Calculated Results
    @Published var calculatedCalorieGoal: Int = 0
    
    // MARK: - Dependencies
    private let userUseCases: UserUseCases
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(userUseCases: UserUseCases = DIContainer.shared.userUseCases) {
        self.userUseCases = userUseCases
        setupCalculationObservers()
    }
    
    // MARK: - Navigation
    func nextStep() {
        guard canProceedToNextStep else { return }
        
        if let nextStep = ProfileSetupStep(rawValue: currentStep.rawValue + 1) {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentStep = nextStep
            }
            
            if currentStep == .summary {
                calculateCalorieGoal()
            }
        }
    }
    
    func previousStep() {
        if let previousStep = ProfileSetupStep(rawValue: currentStep.rawValue - 1) {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentStep = previousStep
            }
        }
    }
    
    var canProceedToNextStep: Bool {
        switch currentStep {
        case .personalInfo:
            return isPersonalInfoValid
        case .fitnessGoals:
            return true // Always valid since we have defaults
        case .summary:
            return false // Can't proceed from summary
        }
    }
    
    var isPersonalInfoValid: Bool {
        return ProfileFormValidator.validatePersonalInfo(
            name: name,
            age: age,
            height: height,
            weight: weight
        ) == nil
    }
    
    // MARK: - Calorie Calculation
    private func setupCalculationObservers() {
        // Recalculate when relevant fields change
        Publishers.CombineLatest4($age, $height, $weight, $gender)
            .combineLatest($activityLevel, $fitnessGoal)
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                if self?.currentStep == .summary {
                    self?.calculateCalorieGoal()
                }
            }
            .store(in: &cancellables)
    }
    
    private func calculateCalorieGoal() {
        guard let ageInt = Int(age),
              let heightDouble = Double(height),
              let weightDouble = Double(weight) else {
            calculatedCalorieGoal = 2000 // Default fallback
            return
        }
        
        calculatedCalorieGoal = CalorieCalculator.calculateDailyCalorieGoal(
            age: ageInt,
            height: heightDouble,
            weight: weightDouble,
            gender: gender,
            activityLevel: activityLevel,
            fitnessGoal: fitnessGoal
        )
    }
    
    // MARK: - Profile Completion
    func completeProfileSetup(for user: User) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Create user profile
            let profile = UserProfile(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                age: Int(age) ?? 25,
                height: Double(height) ?? 170,
                weight: Double(weight) ?? 70,
                gender: gender.rawValue,
                activityLevel: activityLevel.rawValue,
                fitnessGoal: fitnessGoal
            )
            
            // Update user with profile and calculated calorie goal
            var updatedUser = user
            updatedUser.profile = profile
            updatedUser.dailyCalorieGoal = calculatedCalorieGoal
            
            // Save to repository
            let savedUser = try await userUseCases.updateUserProfile(updatedUser, profile: profile)
            
            // Profile setup complete!
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // MARK: - Helper Methods
    func resetForm() {
        currentStep = .personalInfo
        name = ""
        age = ""
        height = ""
        weight = ""
        gender = .male
        fitnessGoal = .maintainWeight
        activityLevel = .moderate
        calculatedCalorieGoal = 0
        errorMessage = nil
    }
    
    var progressPercentage: Double {
        return Double(currentStep.rawValue + 1) / Double(ProfileSetupStep.allCases.count)
    }
    
    // MARK: - Validation
    func validateCurrentStep() -> ProfileSetupError? {
        switch currentStep {
        case .personalInfo:
            return ProfileFormValidator.validatePersonalInfo(
                name: name,
                age: age,
                height: height,
                weight: weight
            )
        case .fitnessGoals, .summary:
            return nil
        }
    }
}
