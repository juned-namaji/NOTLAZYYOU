import SwiftUI

struct SummaryStepView: View {
    let name: String
    let age: String
    let height: String
    let weight: String
    let gender: Gender
    let fitnessGoal: FitnessGoal
    let activityLevel: ActivityLevel
    let calculatedCalorieGoal: Int
    
    var body: some View {
        VStack(spacing: 24) {
            // Success Header
            successHeader
            
            // Summary Cards
            summaryCards
        }
    }
    
    // MARK: - Success Header
    private var successHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: ProfileSetupStep.summary.icon)
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text("Profile Complete!")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("Here's your personalized nutrition plan")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom, 8)
    }
    
    // MARK: - Summary Cards
    private var summaryCards: some View {
        VStack(spacing: 16) {
            // Personal Info Card
            personalInfoCard
            
            // Goals Card
            goalsCard
            
            // Calorie Goal Card
            calorieGoalCard
        }
    }
    
    // MARK: - Personal Info Card
    private var personalInfoCard: some View {
        summaryCard(
            title: "Personal Information",
            icon: "person.fill",
            content: [
                ("Name", name),
                ("Age", "\(age) years"),
                ("Height", "\(height) cm"),
                ("Weight", "\(weight) kg"),
                ("Gender", gender.displayName)
            ]
        )
    }
    
    // MARK: - Goals Card
    private var goalsCard: some View {
        summaryCard(
            title: "Fitness Goals",
            icon: "target",
            content: [
                ("Goal", fitnessGoal.rawValue.capitalized),
                ("Activity Level", activityLevel.shortDisplayName)
            ]
        )
    }
    
    // MARK: - Calorie Goal Card
    private var calorieGoalCard: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                Text("Daily Calorie Goal")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            Text("\(calculatedCalorieGoal)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing)
                )
            
            Text("calories per day")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            // Goal explanation
            Text(goalExplanation)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }
    
    // MARK: - Summary Card Helper
    private func summaryCard(title: String, icon: String, content: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.green)
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 8) {
                ForEach(content, id: \.0) { item in
                    HStack {
                        Text(item.0)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(item.1)
                            .fontWeight(.medium)
                    }
                    .font(.subheadline)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }
    
    // MARK: - Goal Explanation
    private var goalExplanation: String {
        switch fitnessGoal {
        case .loseWeight:
            return "Calculated for healthy weight loss (deficit of ~500 calories/day)"
        case .gainWeight:
            return "Calculated for healthy weight gain (surplus of ~500 calories/day)"
        case .getLean:
            return "Calculated for body recomposition (slight deficit with high protein)"
        case .maintainWeight:
            return "Calculated to maintain your current weight"
        }
    }
}

#Preview {
    SummaryStepView(
        name: "John Doe",
        age: "25",
        height: "175",
        weight: "70",
        gender: .male,
        fitnessGoal: .maintainWeight,
        activityLevel: .moderate,
        calculatedCalorieGoal: 2200
    )
    .padding()
}
