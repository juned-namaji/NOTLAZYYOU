import SwiftUI

struct GenericButton: View {
    // MARK: - Button Style Enum
    enum ButtonStyle {
        case primary
        case secondary
        case outline
        case text
        case destructive
        case social
        
        var defaultConfiguration: Configuration {
            switch self {
            case .primary:
                return Configuration(
                    backgroundColor: .clear,
                    backgroundGradient: LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing),
                    foregroundColor: .white,
                    borderColor: .clear,
                    borderWidth: 0
                )
            case .secondary:
                return Configuration(
                    backgroundColor: Color(.systemGray6),
                    foregroundColor: .primary,
                    borderColor: .clear,
                    borderWidth: 0
                )
            case .outline:
                return Configuration(
                    backgroundColor: .clear,
                    foregroundColor: .green,
                    borderColor: .green,
                    borderWidth: 1
                )
            case .text:
                return Configuration(
                    backgroundColor: .clear,
                    foregroundColor: .green,
                    borderColor: .clear,
                    borderWidth: 0,
                    height: nil
                )
            case .destructive:
                return Configuration(
                    backgroundColor: Color.red.opacity(0.1),
                    foregroundColor: .red,
                    borderColor: .clear,
                    borderWidth: 0
                )
            case .social:
                return Configuration(
                    backgroundColor: Color(.systemBackground),
                    foregroundColor: .primary,
                    borderColor: .gray.opacity(0.3),
                    borderWidth: 1
                )
            }
        }
    }
    
    // MARK: - Configuration
    struct Configuration {
        var cornerRadius: CGFloat = 16
        var backgroundColor: Color = .clear
        var backgroundGradient: LinearGradient? = nil
        var foregroundColor: Color = .white
        var borderColor: Color = .clear
        var borderWidth: CGFloat = 0
        var height: CGFloat? = 56
        var horizontalPadding: CGFloat = 24
        var verticalPadding: CGFloat = 16
        var font: Font = .body
        var fontWeight: Font.Weight = .semibold
        var iconSpacing: CGFloat = 8
        var disabledOpacity: Double = 0.6
        var pressedScale: CGFloat = 0.98
    }
    
    // MARK: - Properties
    let title: String
    let action: () -> Void
    var icon: String? = nil
    var iconPosition: IconPosition = .leading
    var style: ButtonStyle = .primary
    var configuration: Configuration? = nil
    var isLoading: Bool = false
    var isDisabled: Bool = false
    
    enum IconPosition {
        case leading, trailing
    }
    
    @State private var isPressed = false
    
    private var finalConfiguration: Configuration {
        configuration ?? style.defaultConfiguration
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: finalConfiguration.iconSpacing) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: finalConfiguration.foregroundColor))
                        .scaleEffect(0.8)
                } else {
                    // Leading icon
                    if let icon = icon, iconPosition == .leading {
                        Image(systemName: icon)
                            .font(finalConfiguration.font)
                    }
                    
                    // Title
                    Text(title)
                        .font(finalConfiguration.font)
                        .fontWeight(finalConfiguration.fontWeight)
                    
                    // Trailing icon
                    if let icon = icon, iconPosition == .trailing {
                        Image(systemName: icon)
                            .font(finalConfiguration.font)
                    }
                }
            }
            .foregroundColor(finalConfiguration.foregroundColor)
            .frame(maxWidth: .infinity)
            .frame(height: finalConfiguration.height)
            .padding(.horizontal, finalConfiguration.horizontalPadding)
            .padding(.vertical, finalConfiguration.verticalPadding)
            .background(
                Group {
                    if let gradient = finalConfiguration.backgroundGradient {
                        gradient
                    } else {
                        finalConfiguration.backgroundColor
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: finalConfiguration.cornerRadius)
                    .stroke(finalConfiguration.borderColor, lineWidth: finalConfiguration.borderWidth)
            )
            .cornerRadius(finalConfiguration.cornerRadius)
        }
        .disabled(isDisabled || isLoading)
        .opacity(isDisabled ? finalConfiguration.disabledOpacity : 1.0)
        .scaleEffect(isPressed ? finalConfiguration.pressedScale : 1.0)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

// MARK: - Convenience Initializers
extension GenericButton {
    /// Primary action button
    static func primary(
        title: String,
        action: @escaping () -> Void,
        icon: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false
    ) -> GenericButton {
        GenericButton(
            title: title,
            action: action,
            icon: icon,
            style: .primary,
            isLoading: isLoading,
            isDisabled: isDisabled
        )
    }
    
    /// Secondary action button
    static func secondary(
        title: String,
        action: @escaping () -> Void,
        icon: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false
    ) -> GenericButton {
        GenericButton(
            title: title,
            action: action,
            icon: icon,
            style: .secondary,
            isLoading: isLoading,
            isDisabled: isDisabled
        )
    }
    
    /// Outline button
    static func outline(
        title: String,
        action: @escaping () -> Void,
        icon: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false
    ) -> GenericButton {
        GenericButton(
            title: title,
            action: action,
            icon: icon,
            style: .outline,
            isLoading: isLoading,
            isDisabled: isDisabled
        )
    }
    
    /// Social login button (like Google Sign-In)
    static func social(
        title: String,
        action: @escaping () -> Void,
        icon: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false
    ) -> GenericButton {
        GenericButton(
            title: title,
            action: action,
            icon: icon,
            style: .social,
            isLoading: isLoading,
            isDisabled: isDisabled
        )
    }
    
    /// Destructive action button
    static func destructive(
        title: String,
        action: @escaping () -> Void,
        icon: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false
    ) -> GenericButton {
        GenericButton(
            title: title,
            action: action,
            icon: icon,
            style: .destructive,
            isLoading: isLoading,
            isDisabled: isDisabled
        )
    }
}

#Preview {
    VStack(spacing: 16) {
        GenericButton.primary(
            title: "Sign In & Continue! ✨",
            action: {},
            isLoading: false
        )
        
        GenericButton.social(
            title: "Continue with Google",
            action: {},
            icon: "globe"
        )
        
        GenericButton.outline(
            title: "Secondary Action",
            action: {}
        )
        
        GenericButton.destructive(
            title: "Delete Account",
            action: {},
            icon: "trash"
        )
        
        GenericButton(
            title: "Loading...",
            action: {},
            style: .primary,
            isLoading: true
        )
    }
    .padding()
}
