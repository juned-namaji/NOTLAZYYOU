import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @EnvironmentObject var authViewModel: AuthViewModel
    
    // Initialize ViewModels with dependency injection
    @StateObject private var dashboardViewModel = DashboardViewModel(
        mealUseCases: DIContainer.shared.mealUseCases,
        userUseCases: DIContainer.shared.userUseCases
    )
    
    @StateObject private var mealLogViewModel = MealLogViewModel(
        mealUseCases: DIContainer.shared.mealUseCases
    )
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .environmentObject(dashboardViewModel)
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                    Text("Home")
                }
                .tag(0)
            
            MealLogView()
                .environmentObject(mealLogViewModel)
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "plus.circle.fill" : "plus.circle")
                    Text("Log Meal")
                }
                .tag(1)
            
            AnalyticsView()
                .environmentObject(dashboardViewModel) // Reuse dashboard data
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "chart.bar.fill" : "chart.bar")
                    Text("Analytics")
                }
                .tag(2)
            
            ProfileView()
                .tabItem {
                    Image(systemName: selectedTab == 3 ? "person.fill" : "person")
                    Text("Profile")
                }
                .tag(3)
        }
        .accentColor(.green)
        .onAppear {
            // Pass current user to ViewModels when available
            if let currentUser = authViewModel.currentUser {
                dashboardViewModel.setCurrentUser(currentUser)
                mealLogViewModel.setCurrentUserId(currentUser.id)
            }
        }
        .onChange(of: authViewModel.currentUser) { user in
            // Update ViewModels when user changes
            if let user = user {
                dashboardViewModel.setCurrentUser(user)
                mealLogViewModel.setCurrentUserId(user.id)
            }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthViewModel())
}
