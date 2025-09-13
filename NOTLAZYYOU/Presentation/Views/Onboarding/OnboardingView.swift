import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        ProfileSetupView()
            .environmentObject(authViewModel)
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AuthViewModel())
}
