import SwiftUI

struct PersonalInfoStepView: View {
    @Binding var name: String
    @Binding var age: String
    @Binding var height: String
    @Binding var weight: String
    @Binding var gender: Gender
    let errorMessage: String?
    
    var body: some View {
        VStack(spacing: 24) {
            // Welcome Message
            welcomeHeader
            
            // Form Fields
            formFields
            
            // Error Message
            if let errorMessage = errorMessage {
                errorMessageView(errorMessage)
            }
        }
    }
    
    // MARK: - Welcome Header
    private var welcomeHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: ProfileSetupStep.personalInfo.icon)
                .font(.system(size: 60))
                .foregroundStyle(
                    LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            
            Text("Let's get to know you better!")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("This helps us calculate your personalized calorie goals")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom, 8)
    }
    
    // MARK: - Form Fields
    private var formFields: some View {
        VStack(spacing: 20) {
            GenericTextField(
                title: "Full Name",
                text: $name,
                placeholder: "Enter your full name",
                icon: "person.fill"
            )
            
            HStack(spacing: 16) {
                GenericTextField(
                    title: "Age",
                    text: $age,
                    placeholder: "25",
                    keyboardType: .numberPad,
                    icon: "calendar"
                )
                
                GenericPicker.gender(
                    selection: $gender
                )
            }
            
            HStack(spacing: 16) {
                GenericTextField(
                    title: "Height (cm)",
                    text: $height,
                    placeholder: "170",
                    keyboardType: .decimalPad,
                    icon: "ruler"
                )
                
                GenericTextField(
                    title: "Weight (kg)",
                    text: $weight,
                    placeholder: "70",
                    keyboardType: .decimalPad,
                    icon: "scalemass"
                )
            }
        }
    }
    
    // MARK: - Error Message View
    private func errorMessageView(_ message: String) -> some View {
        Text(message)
            .font(.caption)
            .foregroundColor(.red)
            .padding(.horizontal)
            .multilineTextAlignment(.center)
    }
}

#Preview {
    PersonalInfoStepView(
        name: .constant(""),
        age: .constant(""),
        height: .constant(""),
        weight: .constant(""),
        gender: .constant(.male),
        errorMessage: nil
    )
    .padding()
}
