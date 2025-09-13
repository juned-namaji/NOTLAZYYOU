import SwiftUI

struct MealLogView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var mealLogViewModel: MealLogViewModel
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "fork.knife.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                        
                        VStack(spacing: 4) {
                            Text("What did you eat?")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text("Describe your meal and let AI do the math! 🤖✨")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    
                    // Meal Type Selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Meal Type")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(MealType.allCases, id: \.self) { mealType in
                                Button(action: {
                                    mealLogViewModel.selectedMealType = mealType
                                }) {
                                    VStack(spacing: 8) {
                                        Text(mealType.emoji)
                                            .font(.title)
                                        
                                        Text(mealType.displayName)
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .multilineTextAlignment(.center)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 80)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(mealLogViewModel.selectedMealType == mealType ? Color.green.opacity(0.2) : Color(.systemGray6))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(mealLogViewModel.selectedMealType == mealType ? Color.green : Color.clear, lineWidth: 2)
                                            )
                                    )
                                    .foregroundColor(mealLogViewModel.selectedMealType == mealType ? .green : .primary)
                                }
                            }
                        }
                    }
                    
                    // Meal Description Input
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Describe Your Meal")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            ZStack(alignment: .topLeading) {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.systemGray6))
                                    .frame(minHeight: 120)
                                
                                if mealLogViewModel.mealDescription.isEmpty {
                                    Text(getPlaceholderText())
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 16)
                                }
                                
                                TextEditor(text: $mealLogViewModel.mealDescription)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 12)
                                    .background(Color.clear)
                                    .focused($isTextFieldFocused)
                                    .scrollContentBackground(.hidden)
                            }
                            
                            Text("💡 Be specific! Include portions, cooking methods, and ingredients for better accuracy.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 4)
                        }
                    }
                    
                    // AI Processing Info
                    HStack(spacing: 12) {
                        Image(systemName: "brain.head.profile")
                            .font(.title3)
                            .foregroundColor(.purple)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("AI-Powered Analysis")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            
                            Text("Our AI will analyze your meal and calculate calories, protein, carbs, and fats automatically!")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.purple.opacity(0.1))
                    )
                    
                    // Submit Button (Coming Soon)
                    VStack(spacing: 12) {
                        Text("AI Integration Coming Soon! 🚧")
                            .font(.caption)
                            .foregroundColor(.orange)
                        
                        Button(action: {
                            Task {
                                await mealLogViewModel.logMeal()
                                isTextFieldFocused = false
                            }
                        }) {
                            HStack {
                                if mealLogViewModel.isLoading {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .foregroundColor(.white)
                                }
                                Text(mealLogViewModel.isLoading ? "Analyzing..." : "Log \(mealLogViewModel.selectedMealType.displayName) 🚀")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    colors: !mealLogViewModel.mealDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? [.green, .mint] : [.gray.opacity(0.3)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(16)
                        }
                        .disabled(mealLogViewModel.mealDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || mealLogViewModel.isLoading)
                    }
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
            .navigationTitle("Log Your Meal")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear") {
                        mealLogViewModel.mealDescription = ""
                        mealLogViewModel.selectedMealType = .breakfast
                        mealLogViewModel.clearMessages()
                        isTextFieldFocused = false
                    }
                    .foregroundColor(.green)
                }
            }
        }
        .alert("Error", isPresented: .constant(mealLogViewModel.errorMessage != nil)) {
            Button("OK") {
                mealLogViewModel.clearMessages()
            }
        } message: {
            Text(mealLogViewModel.errorMessage ?? "")
        }
        .alert("Success", isPresented: .constant(mealLogViewModel.successMessage != nil)) {
            Button("OK") {
                mealLogViewModel.clearMessages()
            }
        } message: {
            Text(mealLogViewModel.successMessage ?? "")
        }
    }
    
    private func getPlaceholderText() -> String {
        switch mealLogViewModel.selectedMealType {
        case .breakfast:
            return "e.g., 2 eggs, toast with butter, orange juice"
        case .lunch:
            return "e.g., chicken salad sandwich, apple, water"
        case .snacks:
            return "e.g., handful of almonds, banana, cookies"
        case .dinner:
            return "e.g., grilled salmon, rice, steamed broccoli"
        case .extras:
            return "e.g., late night snack, dessert, drinks"
        }
    }
}

#Preview {
    MealLogView()
        .environmentObject(AuthViewModel())
}
