import Foundation
import Combine

class AuthUseCases {
    private let authRepository: AuthRepositoryProtocol
    
    init(authRepository: AuthRepositoryProtocol) {
        self.authRepository = authRepository
    }
    
    func signIn(email: String, password: String) async throws -> User {
        guard !email.isEmpty, !password.isEmpty else {
            throw AuthError.invalidCredentials
        }
        
        guard isValidEmail(email) else {
            throw AuthError.invalidEmail
        }
        
        return try await authRepository.signIn(email: email, password: password)
    }
    
    func signUp(email: String, password: String) async throws -> User {
        guard !email.isEmpty, !password.isEmpty else {
            throw AuthError.invalidCredentials
        }
        
        guard isValidEmail(email) else {
            throw AuthError.invalidEmail
        }
        
        guard password.count >= 6 else {
            throw AuthError.weakPassword
        }
        
        return try await authRepository.signUp(email: email, password: password)
    }
    
    func signInWithGoogle() async throws -> User {
        return try await authRepository.signInWithGoogle()
    }
    
    func signOut() async throws {
        try await authRepository.signOut()
    }
    
    func getCurrentUser() -> User? {
        return authRepository.getCurrentUser()
    }
    
    func authStatePublisher() -> AnyPublisher<User?, Never> {
        return authRepository.authStatePublisher()
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
}

enum AuthError: LocalizedError {
    case invalidCredentials
    case invalidEmail
    case weakPassword
    case userNotFound
    case emailAlreadyInUse
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Please enter valid credentials"
        case .invalidEmail:
            return "Please enter a valid email address"
        case .weakPassword:
            return "Password must be at least 6 characters"
        case .userNotFound:
            return "User not found"
        case .emailAlreadyInUse:
            return "Email is already in use"
        }
    }
}
