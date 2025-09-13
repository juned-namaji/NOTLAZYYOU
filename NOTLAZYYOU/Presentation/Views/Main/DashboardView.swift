import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var dashboardViewModel: DashboardViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Hey there! 👋")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text("Ready to track your nutrition!")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            Task {
                                await authViewModel.signOut()
                            }
                        }) {
                            Image(systemName: "person.circle")
                                .font(.title2)
                                .foregroundColor(.green)
                        }
                    }
                    
                    // Calorie Progress Card
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Today's Calories")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                HStack(alignment: .firstTextBaseline, spacing: 4) {
                                    Text("\(dashboardViewModel.calorieProgress?.consumed ?? 0)")
                                        .font(.largeTitle)
                                        .fontWeight(.bold)
                                        .foregroundColor(.green)
                                    
                                    Text("/ \(dashboardViewModel.calorieProgress?.goal ?? 2000)")
                                        .font(.title3)
                                        .foregroundColor(.secondary)
                                }
                                
                                Text("\(dashboardViewModel.calorieProgress?.remaining ?? 2000) calories remaining")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            // Circular Progress
                            ZStack {
                                Circle()
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                                    .frame(width: 80, height: 80)
                                
                                Circle()
                                    .trim(from: 0, to: CGFloat(dashboardViewModel.calorieProgress?.percentage ?? 0) / 100)
                                    .stroke(
                                        LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing),
                                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                                    )
                                    .frame(width: 80, height: 80)
                                    .rotationEffect(.degrees(-90))
                                    .animation(.easeInOut(duration: 0.5), value: dashboardViewModel.calorieProgress?.percentage)
                                
                                Text("\(Int(dashboardViewModel.calorieProgress?.percentage ?? 0))%")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemGray6))
                    )
                    
                    // Meals or Empty State
                    if let dailyLog = dashboardViewModel.dailyLog, !dailyLog.meals.isEmpty {
                        // Recent Meals
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Today's Meals")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            ForEach(dailyLog.meals.prefix(3), id: \.id) { meal in
                                HStack {
                                    Text(meal.type.emoji)
                                        .font(.title2)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(meal.description)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .lineLimit(1)
                                        
                                        Text("\(meal.nutrition.calories) cal")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Text(meal.type.displayName)
                                        .font(.caption)
                                        .foregroundColor(.green)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(Color.green.opacity(0.1))
                                        )
                                }
                                .padding(.vertical, 8)
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemGray6))
                        )
                    } else {
                        // Empty State
                        VStack(spacing: 16) {
                            Image(systemName: "fork.knife.circle")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            
                            VStack(spacing: 8) {
                                Text("No meals logged yet")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Text("Tap the + tab to log your first meal and start tracking your nutrition!")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(32)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemGray6))
                        )
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
            .navigationTitle("NOTLAZYYOU")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await dashboardViewModel.loadDashboardData()
            }
        }
        .task {
            await dashboardViewModel.loadDashboardData()
        }
        .alert("Error", isPresented: .constant(dashboardViewModel.errorMessage != nil)) {
            Button("OK") {
                dashboardViewModel.errorMessage = nil
            }
        } message: {
            Text(dashboardViewModel.errorMessage ?? "")
        }
    }
}

#Preview {
    DashboardView()
        .environmentObject(AuthViewModel())
}
