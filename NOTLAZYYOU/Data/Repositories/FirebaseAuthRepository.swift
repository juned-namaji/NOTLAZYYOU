import Foundation
import FirebaseAuth
import GoogleSignIn
import Combine

class FirebaseAuthRepository: AuthRepositoryProtocol {
    private let userRepository: UserRepositoryProtocol
    private let authStateSubject = CurrentValueSubject<User?, Never>(nil)

    init(userRepository: UserRepositoryProtocol) {
        self.userRepository = userRepository
        setupAuthStateListener()
    }

    func signIn(email: String, password: String) async throws -> User {
        do {
            let authResult = try await Auth.auth().signIn(withEmail: email, password: password)
            guard let user = try await userRepository.getUser(id: authResult.user.uid) else {
                throw AuthError.userNotFound
            }
            authStateSubject.send(user)
            return user
        } catch let error as NSError {
            throw mapFirebaseError(error)
        }
    }

    func signUp(email: String, password: String) async throws -> User {
        do {
            let authResult = try await Auth.auth().createUser(withEmail: email, password: password)

            // Create user profile in Firestore
            let newUser = User(
                id: authResult.user.uid,
                email: email,
                profile: nil,
                dailyCalorieGoal: nil,
                createdAt: Date()
            )

            try await userRepository.saveUser(newUser)
            authStateSubject.send(newUser)
            return newUser
        } catch let error as NSError {
            throw mapFirebaseError(error)
        }
    }

    func signInWithGoogle() async throws -> User {
        guard let presentingViewController = await UIApplication.shared.windows.first?.rootViewController else {
            throw AuthError.invalidCredentials
        }
        
        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController)
            
            guard let idToken = result.user.idToken?.tokenString else {
                throw AuthError.invalidCredentials
            }
            
            let credential = GoogleAuthProvider.credential(withIDToken: idToken,
                                                         accessToken: result.user.accessToken.tokenString)
            
            let authResult = try await Auth.auth().signIn(with: credential)
            
            // Check if user already exists
            if let existingUser = try await userRepository.getUser(id: authResult.user.uid) {
                authStateSubject.send(existingUser)
                return existingUser
            } else {
                // Create new user profile
                let newUser = User(
                    id: authResult.user.uid,
                    email: authResult.user.email ?? "",
                    profile: nil,
                    dailyCalorieGoal: nil,
                    createdAt: Date()
                )
                
                try await userRepository.saveUser(newUser)
                authStateSubject.send(newUser)
                return newUser
            }
        } catch let error as NSError {
            throw mapFirebaseError(error)
        }
    }
    
    func signOut() async throws {
        do {
            try Auth.auth().signOut()
            GIDSignIn.sharedInstance.signOut()
            authStateSubject.send(nil)
        } catch let error as NSError {
            throw mapFirebaseError(error)
        }
    }

    func getCurrentUser() -> User? {
        return authStateSubject.value
    }

    func authStatePublisher() -> AnyPublisher<User?, Never> {
        return authStateSubject.eraseToAnyPublisher()
    }

    private func setupAuthStateListener() {
        Auth.auth().addStateDidChangeListener { [weak self] _, firebaseUser in
            Task {
                if let firebaseUser = firebaseUser {
                    do {
                        let user = try await self?.userRepository.getUser(id: firebaseUser.uid)
                        await MainActor.run {
                            self?.authStateSubject.send(user)
                        }
                    } catch {
                        await MainActor.run {
                            self?.authStateSubject.send(nil)
                        }
                    }
                } else {
                    await MainActor.run {
                        self?.authStateSubject.send(nil)
                    }
                }
            }
        }
    }

    private func mapFirebaseError(_ error: NSError) -> AuthError {
        guard let errorCode = AuthErrorCode(rawValue: error.code) else {
            return .invalidCredentials
        }

        switch errorCode {
        case .userNotFound:
            return .userNotFound
        case .wrongPassword, .invalidCredential:
            return .invalidCredentials
        case .emailAlreadyInUse:
            return .emailAlreadyInUse
        case .weakPassword:
            return .weakPassword
        case .invalidEmail:
            return .invalidEmail
        default:
            return .invalidCredentials
        }
    }
}
