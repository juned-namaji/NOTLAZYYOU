import SwiftUI

struct FitnessGoalsStepView: View {
    @Binding var fitnessGoal: FitnessGoal
    @Binding var activityLevel: ActivityLevel
    
    var body: some View {
        VStack(spacing: 24) {
            // Welcome Message
            welcomeHeader
            
            // Goal Selection
            goalSelectionFields
            
            // Goal Description
            goalDescriptionCard
        }
    }
    
    // MARK: - Welcome Header
    private var welcomeHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: ProfileSetupStep.fitnessGoals.icon)
                .font(.system(size: 60))
                .foregroundStyle(
                    LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            
            Text("What's your fitness goal?")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("We'll adjust your calorie target based on your goal")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom, 8)
    }
    
    // MARK: - Goal Selection Fields
    private var goalSelectionFields: some View {
        VStack(spacing: 20) {
            GenericPicker.fitnessGoal(
                selection: $fitnessGoal
            )
            
            GenericPicker.activityLevel(
                selection: $activityLevel
            )
        }
    }
    
    // MARK: - Goal Description Card
    private var goalDescriptionCard: some View {
        VStack(spacing: 16) {
            // Fitness Goal Description
            goalDescriptionSection(
                title: "Your Goal",
                description: fitnessGoal.description,
                icon: "target"
            )
            
            // Activity Level Description
            goalDescriptionSection(
                title: "Activity Level",
                description: activityLevel.description,
                icon: "figure.run"
            )
        }
    }
    
    // MARK: - Goal Description Section
    private func goalDescriptionSection(title: String, description: String, icon: String) -> some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.green)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                Spacer()
            }
            
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
}

#Preview {
    FitnessGoalsStepView(
        fitnessGoal: .constant(.maintainWeight),
        activityLevel: .constant(.moderate)
    )
    .padding()
}
