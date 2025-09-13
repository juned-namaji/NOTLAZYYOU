import SwiftUI

struct GenericTextField: View {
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
    }
    
    // MARK: - Properties
    let title: String
    @Binding var text: String
    let placeholder: String
    var keyboardType: UIKeyboardType = .default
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
                
                // Text Field
                TextField(placeholder, text: $text)
                    .keyboardType(keyboardType)
                    .autocapitalization(.none)
                    .disableAutocorrection(keyboardType == .emailAddress)
                    .focused($isFocused)
                    .onChange(of: isFocused) { focused in
                        onEditingChanged?(focused)
                    }
                    .onSubmit {
                        onCommit?()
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
extension GenericTextField {
    /// Email field preset
    static func email(
        title: String = "Email",
        text: Binding<String>,
        placeholder: String = "your.email@example.com",
        configuration: Configuration = Configuration()
    ) -> GenericTextField {
        GenericTextField(
            title: title,
            text: text,
            placeholder: placeholder,
            keyboardType: .emailAddress,
            icon: "envelope.fill",
            configuration: configuration
        )
    }
    
    /// Search field preset
    static func search(
        title: String = "Search",
        text: Binding<String>,
        placeholder: String = "Search...",
        configuration: Configuration = Configuration()
    ) -> GenericTextField {
        GenericTextField(
            title: title,
            text: text,
            placeholder: placeholder,
            keyboardType: .default,
            icon: "magnifyingglass",
            configuration: configuration
        )
    }
}

#Preview {
    VStack(spacing: 20) {
        GenericTextField.email(
            text: .constant(""),
            placeholder: "Enter your email"
        )
        
        GenericTextField(
            title: "Custom Field",
            text: .constant(""),
            placeholder: "Enter text",
            icon: "person.fill"
        )
        
        GenericTextField(
            title: "No Icon Field",
            text: .constant(""),
            placeholder: "No icon here",
            icon: nil
        )
    }
    .padding()
}
