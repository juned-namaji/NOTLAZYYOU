# NOTLAZYYOU - iOS Calorie Tracking App 🍎📱

A comprehensive iOS calorie tracking application built with SwiftUI, featuring AI-powered nutrition analysis and clean architecture principles.

## ✨ Features

- **AI-Powered Nutrition Analysis**: Describe any meal and get automatic calorie and macronutrient breakdown using OpenAI
- **Smart Meal Logging**: Support for 5 meal categories (Breakfast, Lunch, Snacks, Dinner, Extras)
- **Real-time Progress Tracking**: Visual calorie progress with animated charts and progress bars
- **Personalized Goals**: Custom calorie goals based on user profile (age, weight, height, activity level, fitness goals)
- **Firebase Integration**: Secure user authentication and data storage
- **Google Sign-In**: Quick authentication with Google accounts
- **Offline Resilience**: Fallback nutrition estimates when AI service is unavailable
- **Beautiful UI**: Modern, intuitive interface with loading states and smooth animations

## 🏗️ Architecture

Built using **Clean Architecture** principles with clear separation of concerns:

```
├── Domain/
│   ├── Entities/          # Core business models (User, Meal, DailyLog, Nutrition)
│   ├── Models/            # Supporting models (CalorieProgress, NutritionBreakdown)
│   ├── Protocols/         # Repository and service interfaces
│   └── UseCases/          # Business logic (AuthUseCases, UserUseCases, MealUseCases)
├── Data/
│   ├── Repositories/      # Firebase repository implementations
│   └── Services/          # External services (OpenAI integration)
├── Presentation/
│   ├── Views/            # SwiftUI views organized by feature
│   ├── ViewModels/       # MVVM pattern implementation
│   └── GenericUI/        # Reusable UI components
└── Core/
    └── DIContainer.swift # Dependency injection container
```

## 🚀 Getting Started

### Prerequisites

- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+

### Setup

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd NOTLAZYYOU
   ```

2. **Configure Firebase**
   - Add your `GoogleService-Info.plist` file to the project
   - Ensure Firebase Authentication and Firestore are enabled

3. **Add OpenAI API Key**
   - Open `Info.plist`
   - Replace `YOUR_OPENAI_API_KEY_HERE` with your actual OpenAI API key
   ```xml
   <key>OPENAI_API_KEY</key>
   <string>your_actual_api_key_here</string>
   ```

4. **Build and Run**
   - Open `NOTLAZYYOU.xcodeproj` in Xcode
   - Select your target device/simulator
   - Press `Cmd + R` to build and run

## 📱 App Flow

1. **Authentication**: Email/password or Google Sign-In
2. **Profile Setup**: 3-step onboarding to collect personal information and calculate calorie goals
3. **Dashboard**: Overview of daily calorie progress and recent meals
4. **Meal Logging**: AI-powered meal description analysis
5. **Analytics**: Progress tracking and nutrition insights

## 🔧 Key Components

### ViewModels
- **AuthViewModel**: Handles authentication state and user management
- **DashboardViewModel**: Manages dashboard data and calorie progress
- **MealLogViewModel**: Handles meal logging and AI nutrition analysis

### Services
- **OpenAIService**: AI-powered nutrition analysis with fallback estimates
- **FirebaseAuthRepository**: User authentication and management
- **FirebaseMealRepository**: Meal data persistence
- **FirebaseUserRepository**: User profile management

### UI Components
- **GenericUI**: Reusable components (TextField, Button, Picker, ProgressBar)
- **MainTabView**: Main navigation with 4 tabs
- **OnboardingView**: 3-step profile setup flow

## 🧮 Calorie Calculation

Uses the **Mifflin-St Jeor Equation** for BMR calculation:
- **Men**: BMR = 10 × weight(kg) + 6.25 × height(cm) - 5 × age(years) + 5
- **Women**: BMR = 10 × weight(kg) + 6.25 × height(cm) - 5 × age(years) - 161

TDEE is calculated by multiplying BMR with activity level factors (1.2 - 1.9).

## 🔒 Security

- API keys are stored in `Info.plist` (not committed to version control)
- Firebase handles secure authentication
- User data is encrypted and stored securely in Firestore

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- OpenAI for nutrition analysis capabilities
- Firebase for backend services
- SwiftUI for the beautiful UI framework

---

**Built with ❤️ using SwiftUI and Clean Architecture**
