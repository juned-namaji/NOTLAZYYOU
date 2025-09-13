import SwiftUI

struct ProfileSetupView: View {
    @StateObject private var viewModel = ProfileSetupViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress Bar
                progressBar
                
                // Content
                ScrollView {
                    VStack(spacing: 24) {
                        stepContent
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 20)
                }
                
                // Navigation Buttons
                navigationButtons
            }
            .navigationBarHidden(true)
            .background(Color(.systemBackground))
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    // MARK: - Progress Bar
    private var progressBar: some View {
        VStack(spacing: 16) {
            GenericProgressBar.stepProgress(
                currentStep: viewModel.currentStep.rawValue + 1,
                totalSteps: ProfileSetupStep.allCases.count
            )
            .padding(.horizontal, 24)
            
            VStack(spacing: 4) {
                Text(viewModel.currentStep.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(viewModel.currentStep.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.top, 20)
        .padding(.bottom, 16)
        .background(Color(.systemBackground))
    }
    
    // MARK: - Step Content
    @ViewBuilder
    private var stepContent: some View {
        switch viewModel.currentStep {
        case .personalInfo:
            PersonalInfoStepView(
                name: $viewModel.name,
                age: $viewModel.age,
                height: $viewModel.height,
                weight: $viewModel.weight,
                gender: $viewModel.gender,
                errorMessage: viewModel.errorMessage
            )
        case .fitnessGoals:
            FitnessGoalsStepView(
                fitnessGoal: $viewModel.fitnessGoal,
                activityLevel: $viewModel.activityLevel
            )
        case .summary:
            SummaryStepView(
                name: viewModel.name,
                age: viewModel.age,
                height: viewModel.height,
                weight: viewModel.weight,
                gender: viewModel.gender,
                fitnessGoal: viewModel.fitnessGoal,
                activityLevel: viewModel.activityLevel,
                calculatedCalorieGoal: viewModel.calculatedCalorieGoal
            )
        }
    }
    
    // MARK: - Navigation Buttons
    private var navigationButtons: some View {
        VStack(spacing: 16) {
            // Error Message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
            
            // Navigation Buttons
            HStack(spacing: 16) {
                // Back Button
                if viewModel.currentStep.rawValue > 0 {
                    GenericButton.secondary(
                        title: "Back",
                        action: {
                            viewModel.previousStep()
                        },
                        icon: "chevron.left"
                    )
                    .frame(maxWidth: .infinity)
                }
                
                // Next/Complete Button
                if viewModel.currentStep == .summary {
                    GenericButton.primary(
                        title: "Complete Setup",
                        action: {
                            Task {
                                if let user = authViewModel.currentUser {
                                    await viewModel.completeProfileSetup(for: user)
                                    if viewModel.errorMessage == nil {
                                        // Profile setup successful
                                        await authViewModel.checkAuthState()
                                    }
                                }
                            }
                        },
                        icon: "checkmark",
                        isLoading: viewModel.isLoading
                    )
                    .frame(maxWidth: .infinity)
                } else {
                    GenericButton.primary(
                        title: "Continue",
                        action: {
                            viewModel.nextStep()
                        },
                        icon: "chevron.right",
                        iconPosition: .trailing,
                        isDisabled: !viewModel.canProceedToNextStep
                    )
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
        .background(Color(.systemBackground))
    }
}

#Preview {
    ProfileSetupView()
        .environmentObject(AuthViewModel())
}
