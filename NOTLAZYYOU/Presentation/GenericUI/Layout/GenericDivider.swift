import SwiftUI

struct GenericDivider: View {
    // MARK: - Configuration
    struct Configuration {
        var lineColor: Color = .gray.opacity(0.3)
        var lineHeight: CGFloat = 1
        var textColor: Color = .secondary
        var textFont: Font = .caption
        var textPadding: CGFloat = 16
        var verticalSpacing: CGFloat = 8
    }
    
    // MARK: - Properties
    var text: String? = nil
    var configuration: Configuration = Configuration()
    
    var body: some View {
        HStack {
            // Leading line
            Rectangle()
                .frame(height: configuration.lineHeight)
                .foregroundColor(configuration.lineColor)
            
            // Text (optional)
            if let text = text {
                Text(text)
                    .font(configuration.textFont)
                    .foregroundColor(configuration.textColor)
                    .padding(.horizontal, configuration.textPadding)
            }
            
            // Trailing line
            Rectangle()
                .frame(height: configuration.lineHeight)
                .foregroundColor(configuration.lineColor)
        }
        .padding(.vertical, configuration.verticalSpacing)
    }
}

// MARK: - Convenience Initializers
extension GenericDivider {
    /// Simple line divider
    static func line(configuration: Configuration = Configuration()) -> GenericDivider {
        GenericDivider(text: nil, configuration: configuration)
    }
    
    /// OR divider for login screens
    static func or(configuration: Configuration = Configuration()) -> GenericDivider {
        GenericDivider(text: "OR", configuration: configuration)
    }
    
    /// Custom text divider
    static func text(_ text: String, configuration: Configuration = Configuration()) -> GenericDivider {
        GenericDivider(text: text, configuration: configuration)
    }
}

#Preview {
    VStack(spacing: 20) {
        GenericDivider.line()
        
        GenericDivider.or()
        
        GenericDivider.text("AND")
        
        GenericDivider(
            text: "Custom",
            configuration: GenericDivider.Configuration(
                lineColor: .blue,
                textColor: .blue,
                textFont: .headline
            )
        )
    }
    .padding()
}
