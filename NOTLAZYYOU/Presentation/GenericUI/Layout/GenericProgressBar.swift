import SwiftUI

struct GenericProgressBar: View {
    // MARK: - Configuration
    struct Configuration {
        var height: CGFloat = 8
        var cornerRadius: CGFloat = 4
        var backgroundColor: Color = Color(.systemGray5)
        var progressColor: Color = .green
        var progressGradient: LinearGradient? = LinearGradient(
            colors: [.green, .mint],
            startPoint: .leading,
            endPoint: .trailing
        )
        var animationDuration: Double = 0.3
        var showPercentage: Bool = false
        var percentageFont: Font = .caption
        var percentageColor: Color = .secondary
    }
    
    // MARK: - Properties
    let progress: Double // 0.0 to 1.0
    var configuration: Configuration = Configuration()
    
    var body: some View {
        VStack(spacing: 8) {
            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: configuration.cornerRadius)
                        .fill(configuration.backgroundColor)
                        .frame(height: configuration.height)
                    
                    // Progress Fill
                    RoundedRectangle(cornerRadius: configuration.cornerRadius)
                        .fill(
                            configuration.progressGradient != nil ?
                            AnyShapeStyle(configuration.progressGradient!) :
                            AnyShapeStyle(configuration.progressColor)
                        )
                        .frame(
                            width: geometry.size.width * max(0, min(1, progress)),
                            height: configuration.height
                        )
                        .animation(.easeInOut(duration: configuration.animationDuration), value: progress)
                }
            }
            .frame(height: configuration.height)
            
            // Percentage Text (optional)
            if configuration.showPercentage {
                HStack {
                    Spacer()
                    Text("\(Int(progress * 100))%")
                        .font(configuration.percentageFont)
                        .foregroundColor(configuration.percentageColor)
                }
            }
        }
    }
}

// MARK: - Convenience Initializers
extension GenericProgressBar {
    /// Step progress bar for multi-step flows
    static func stepProgress(
        currentStep: Int,
        totalSteps: Int,
        configuration: Configuration = Configuration()
    ) -> GenericProgressBar {
        let progress = Double(currentStep + 1) / Double(totalSteps)
        return GenericProgressBar(progress: progress, configuration: configuration)
    }
    
    /// Percentage progress bar with text
    static func percentage(
        progress: Double,
        showText: Bool = true,
        configuration: Configuration = Configuration()
    ) -> GenericProgressBar {
        var config = configuration
        config.showPercentage = showText
        return GenericProgressBar(progress: progress, configuration: config)
    }
    
    /// Calorie progress bar
    static func calorieProgress(
        consumed: Double,
        goal: Double,
        configuration: Configuration = Configuration()
    ) -> GenericProgressBar {
        let progress = min(1.0, consumed / max(1.0, goal))
        var config = configuration
        config.progressGradient = LinearGradient(
            colors: progress > 1.0 ? [.orange, .red] : [.green, .mint],
            startPoint: .leading,
            endPoint: .trailing
        )
        return GenericProgressBar(progress: progress, configuration: config)
    }
}

#Preview {
    VStack(spacing: 30) {
        VStack(alignment: .leading, spacing: 8) {
            Text("Step Progress")
                .font(.headline)
            GenericProgressBar.stepProgress(currentStep: 1, totalSteps: 3)
        }
        
        VStack(alignment: .leading, spacing: 8) {
            Text("Percentage Progress")
                .font(.headline)
            GenericProgressBar.percentage(progress: 0.67, showText: true)
        }
        
        VStack(alignment: .leading, spacing: 8) {
            Text("Calorie Progress")
                .font(.headline)
            GenericProgressBar.calorieProgress(consumed: 1200, goal: 2000)
        }
        
        VStack(alignment: .leading, spacing: 8) {
            Text("Over Goal")
                .font(.headline)
            GenericProgressBar.calorieProgress(consumed: 2200, goal: 2000)
        }
    }
    .padding()
}
