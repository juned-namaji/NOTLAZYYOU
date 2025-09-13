import Foundation
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Form fields
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var isSignUpMode = false
    
    private let authUseCases: AuthUseCases
    private var cancellables = Set<AnyCancellable>()
    
    init(authUseCases: AuthUseCases = DIContainer.shared.authUseCases) {
        self.authUseCases = authUseCases
        setupAuthStateListener()
    }
    
    func signIn() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await authUseCases.signIn(email: email, password: password)
            currentUser = user
            isAuthenticated = true
            clearForm()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func signUp() async {
        guard password == confirmPassword else {
            errorMessage = "Passwords don't match"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await authUseCases.signUp(email: email, password: password)
            currentUser = user
            isAuthenticated = true
            clearForm()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func signInWithGoogle() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await authUseCases.signInWithGoogle()
            currentUser = user
            isAuthenticated = true
            clearForm()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func signOut() async {
        do {
            try await authUseCases.signOut()
            currentUser = nil
            isAuthenticated = false
            clearForm()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func checkAuthState() {
        currentUser = authUseCases.getCurrentUser()
        isAuthenticated = currentUser != nil
    }
    
    func toggleAuthMode() {
        isSignUpMode.toggle()
        errorMessage = nil
        clearForm()
    }
    
    private func setupAuthStateListener() {
        authUseCases.authStatePublisher()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] user in
                self?.currentUser = user
                self?.isAuthenticated = user != nil
            }
            .store(in: &cancellables)
    }
    
    private func clearForm() {
        email = ""
        password = ""
        confirmPassword = ""
    }
    
    var isFormValid: Bool {
        !email.isEmpty && !password.isEmpty && (!isSignUpMode || password == confirmPassword)
    }
}
