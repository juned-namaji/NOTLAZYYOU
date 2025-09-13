import SwiftUI

struct AnalyticsView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Coming Soon Header
                    VStack(spacing: 16) {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                        
                        VStack(spacing: 8) {
                            Text("Analytics Coming Soon! 📊")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text("We're cooking up some amazing insights for you!")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.top, 40)
                    
                    // Feature Preview Cards
                    VStack(spacing: 16) {
                        featureCard(
                            icon: "chart.line.uptrend.xyaxis",
                            title: "Weekly Trends",
                            description: "Track your calorie and macro trends over time",
                            color: .blue
                        )
                        
                        featureCard(
                            icon: "target",
                            title: "Goal Progress",
                            description: "See how you're progressing towards your fitness goals",
                            color: .green
                        )
                        
                        featureCard(
                            icon: "medal.fill",
                            title: "Achievements",
                            description: "Unlock badges and celebrate your milestones",
                            color: .orange
                        )
                        
                        featureCard(
                            icon: "calendar.badge.clock",
                            title: "Meal Timing",
                            description: "Analyze your eating patterns and timing",
                            color: .purple
                        )
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private func featureCard(icon: String, title: String, description: String, color: Color) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }
}

#Preview {
    AnalyticsView()
}
