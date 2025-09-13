import SwiftUI

struct GenericPicker<T: Hashable>: View {
    // MARK: - Configuration
    struct Configuration {
        var cornerRadius: CGFloat = 12
        var backgroundColor: Color = Color(.systemGray6)
        var borderColor: Color = .gray.opacity(0.3)
        var borderWidth: CGFloat = 1
        var horizontalPadding: CGFloat = 16
        var verticalPadding: CGFloat = 16
        var titleFont: Font = .subheadline
        var titleWeight: Font.Weight = .medium
        var spacing: CGFloat = 8
        var iconSpacing: CGFloat = 12
        var iconWidth: CGFloat = 20
    }
    
    // MARK: - Properties
    let title: String
    @Binding var selection: T
    let options: [T]
    let displayName: (T) -> String
    let icon: String?
    var configuration: Configuration = Configuration()
    
    var body: some View {
        VStack(alignment: .leading, spacing: configuration.spacing) {
            // Title
            Text(title)
                .font(configuration.titleFont)
                .fontWeight(configuration.titleWeight)
                .foregroundColor(.primary)
            
            // Picker Container
            HStack(spacing: configuration.iconSpacing) {
                // Icon (optional)
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(.secondary)
                        .frame(width: configuration.iconWidth)
                }
                
                // Picker
                Picker(title, selection: $selection) {
                    ForEach(options, id: \.self) { option in
                        Text(displayName(option))
                            .tag(option)
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, configuration.horizontalPadding)
            .padding(.vertical, configuration.verticalPadding)
            .background(
                RoundedRectangle(cornerRadius: configuration.cornerRadius)
                    .fill(configuration.backgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: configuration.cornerRadius)
                            .stroke(configuration.borderColor, lineWidth: configuration.borderWidth)
                    )
            )
        }
    }
}

// MARK: - Convenience Initializers
extension GenericPicker {
    /// Gender picker preset
    static func gender(
        title: String = "Gender",
        selection: Binding<ProfileSetupViewModel.Gender>,
        configuration: Configuration = Configuration()
    ) -> GenericPicker<ProfileSetupViewModel.Gender> {
        GenericPicker(
            title: title,
            selection: selection,
            options: ProfileSetupViewModel.Gender.allCases,
            displayName: { $0.displayName },
            icon: "person.fill",
            configuration: configuration
        )
    }
    
    /// Activity level picker preset
    static func activityLevel(
        title: String = "Activity Level",
        selection: Binding<ProfileSetupViewModel.ActivityLevel>,
        configuration: Configuration = Configuration()
    ) -> GenericPicker<ProfileSetupViewModel.ActivityLevel> {
        GenericPicker(
            title: title,
            selection: selection,
            options: ProfileSetupViewModel.ActivityLevel.allCases,
            displayName: { $0.displayName },
            icon: "figure.run",
            configuration: configuration
        )
    }
    
    /// Fitness goal picker preset
    static func fitnessGoal(
        title: String = "Fitness Goal",
        selection: Binding<FitnessGoal>,
        configuration: Configuration = Configuration()
    ) -> GenericPicker<FitnessGoal> {
        GenericPicker(
            title: title,
            selection: selection,
            options: [.loseWeight, .gainWeight, .getLean, .maintainWeight],
            displayName: { $0.description },
            icon: "target",
            configuration: configuration
        )
    }
}

#Preview {
    VStack(spacing: 20) {
        GenericPicker.gender(
            selection: .constant(.male)
        )
        
        GenericPicker.activityLevel(
            selection: .constant(.moderate)
        )
        
        GenericPicker.fitnessGoal(
            selection: .constant(.maintainWeight)
        )
    }
    .padding()
}
