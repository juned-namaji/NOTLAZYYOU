import SwiftUI

struct GenericSecureField: View {
    // MARK: - Configuration
    struct Configuration {
        var cornerRadius: CGFloat = 12
        var backgroundColor: Color = Color(.systemGray6)
        var focusedBorderColor: Color = .green
        var unfocusedBorderColor: Color = .clear
        var borderWidth: CGFloat = 2
        var horizontalPadding: CGFloat = 16
        var verticalPadding: CGFloat = 16
        var iconWidth: CGFloat = 20
        var titleFont: Font = .subheadline
        var titleWeight: Font.Weight = .medium
        var spacing: CGFloat = 8
        var iconSpacing: CGFloat = 12
        var showToggleButton: Bool = true
        var toggleButtonColor: Color = .secondary
    }
    
    // MARK: - Properties
    let title: String
    @Binding var text: String
    let placeholder: String
    @Binding var showPassword: Bool
    let icon: String?
    var configuration: Configuration = Configuration()
    var onEditingChanged: ((Bool) -> Void)? = nil
    var onCommit: (() -> Void)? = nil
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: configuration.spacing) {
            // Title
            Text(title)
                .font(configuration.titleFont)
                .fontWeight(configuration.titleWeight)
                .foregroundColor(.primary)
            
            // Input Field
            HStack(spacing: configuration.iconSpacing) {
                // Icon (optional)
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(isFocused ? configuration.focusedBorderColor : .secondary)
                        .frame(width: configuration.iconWidth)
                }
                
                // Secure/Text Field
                if showPassword {
                    TextField(placeholder, text: $text)
                        .focused($isFocused)
                        .onChange(of: isFocused) { focused in
                            onEditingChanged?(focused)
                        }
                        .onSubmit {
                            onCommit?()
                        }
                } else {
                    SecureField(placeholder, text: $text)
                        .focused($isFocused)
                        .onChange(of: isFocused) { focused in
                            onEditingChanged?(focused)
                        }
                        .onSubmit {
                            onCommit?()
                        }
                }
                
                // Toggle Visibility Button
                if configuration.showToggleButton {
                    Button(action: { showPassword.toggle() }) {
                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(configuration.toggleButtonColor)
                    }
                }
            }
            .padding(.horizontal, configuration.horizontalPadding)
            .padding(.vertical, configuration.verticalPadding)
            .background(
                RoundedRectangle(cornerRadius: configuration.cornerRadius)
                    .fill(configuration.backgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: configuration.cornerRadius)
                            .stroke(
                                isFocused ? configuration.focusedBorderColor : configuration.unfocusedBorderColor,
                                lineWidth: configuration.borderWidth
                            )
                    )
            )
        }
    }
}

// MARK: - Convenience Initializers
extension GenericSecureField {
    /// Password field preset
    static func password(
        title: String = "Password",
        text: Binding<String>,
        showPassword: Binding<Bool>,
        placeholder: String = "Enter your password",
        configuration: Configuration = Configuration()
    ) -> GenericSecureField {
        GenericSecureField(
            title: title,
            text: text,
            placeholder: placeholder,
            showPassword: showPassword,
            icon: "lock.fill",
            configuration: configuration
        )
    }
    
    /// Confirm password field preset
    static func confirmPassword(
        title: String = "Confirm Password",
        text: Binding<String>,
        showPassword: Binding<Bool>,
        placeholder: String = "Confirm your password",
        configuration: Configuration = Configuration()
    ) -> GenericSecureField {
        GenericSecureField(
            title: title,
            text: text,
            placeholder: placeholder,
            showPassword: showPassword,
            icon: "lock.fill",
            configuration: configuration
        )
    }
}

#Preview {
    VStack(spacing: 20) {
        GenericSecureField.password(
            text: .constant(""),
            showPassword: .constant(false)
        )
        
        GenericSecureField.confirmPassword(
            text: .constant(""),
            showPassword: .constant(false)
        )
        
        GenericSecureField(
            title: "Custom Secure Field",
            text: .constant(""),
            placeholder: "Enter secret",
            showPassword: .constant(false),
            icon: "key.fill"
        )
    }
    .padding()
}
