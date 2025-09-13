import SwiftUI

struct AuthView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 0) {
                    // Header Section
                    VStack(spacing: 20) {
                        Spacer()
                        
                        // App Logo/Icon
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.green, .mint],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        VStack(spacing: 8) {
                            Text("NOTLAZYYOU")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            
                            Text(authViewModel.isSignUpMode ? "Join the nutrition revolution! 🚀" : "Welcome back, nutrition ninja! 👋")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        
                        Spacer()
                    }
                    .frame(height: geometry.size.height * 0.4)
                    
                    // Form Section
                    VStack(spacing: 24) {
                        VStack(spacing: 16) {
                            // Email Field
                            GenericTextField.email(
                                text: $authViewModel.email,
                                placeholder: "your.email@example.com"
                            )
                            
                            // Password Field
                            GenericSecureField.password(
                                text: $authViewModel.password,
                                showPassword: $showPassword,
                                placeholder: "Enter your password"
                            )
                            
                            // Confirm Password (Sign Up only)
                            if authViewModel.isSignUpMode {
                                GenericSecureField.confirmPassword(
                                    text: $authViewModel.confirmPassword,
                                    showPassword: $showConfirmPassword,
                                    placeholder: "Confirm your password"
                                )
                            }
                        }
                        
                        // Error Message
                        if let errorMessage = authViewModel.errorMessage {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(.horizontal)
                        }
                        
                        // Main Action Button
                        GenericButton.primary(
                            title: authViewModel.isSignUpMode ? "Sign Up & Start Tracking! 🎉" : "Sign In & Continue! ✨",
                            action: {
                                Task {
                                    if authViewModel.isSignUpMode {
                                        await authViewModel.signUp()
                                    } else {
                                        await authViewModel.signIn()
                                    }
                                }
                            },
                            isLoading: authViewModel.isLoading,
                            isDisabled: !authViewModel.isFormValid
                        )
                        
                        // Divider
                        GenericDivider.or()
                        
                        // Google Sign-In Button
                        GenericButton.social(
                            title: "Continue with Google",
                            action: {
                                Task {
                                    await authViewModel.signInWithGoogle()
                                }
                            },
                            icon: "globe",
                            isLoading: authViewModel.isLoading
                        )
                        
                        // Toggle Auth Mode
                        Button(action: authViewModel.toggleAuthMode) {
                            HStack(spacing: 4) {
                                Text(authViewModel.isSignUpMode ? "Already have an account?" : "Don't have an account?")
                                    .foregroundColor(.secondary)
                                Text(authViewModel.isSignUpMode ? "Sign In" : "Sign Up")
                                    .foregroundColor(.green)
                                    .fontWeight(.semibold)
                            }
                            .font(.subheadline)
                        }
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 24)
                    .frame(minHeight: geometry.size.height * 0.6)
                }
            }
        }
        .background(
            LinearGradient(
                colors: [.mint.opacity(0.1), .green.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
}

#Preview {
    AuthView()
        .environmentObject(AuthViewModel())
}
