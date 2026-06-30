import SwiftUI

struct Theme {
    static let backgroundColor = Color(red: 0.04, green: 0.04, blue: 0.06)
    static let cardBackgroundColor = Color(red: 0.08, green: 0.08, blue: 0.12).opacity(0.6)
    static let cardBorderColor = Color.white.opacity(0.1)
    static let secondaryTextColor = Color.gray
    
    struct Gradients {
        static let cpu = LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
        static let memory = LinearGradient(colors: [.purple, Color(red: 0.8, green: 0.2, blue: 0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
        static let storage = LinearGradient(colors: [.orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
        static let network = LinearGradient(colors: [.blue, .teal], startPoint: .topLeading, endPoint: .bottomTrailing)
        static let battery = LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing)
        static let sensors = LinearGradient(colors: [.red, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
        static let dashboard = LinearGradient(colors: [.indigo, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 16
    var borderColor: Color = Theme.cardBorderColor
    var glowColor: Color = .clear
    var glowRadius: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .padding()
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Theme.cardBackgroundColor)
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Color.white.opacity(0.03))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        borderColor,
                        lineWidth: 1
                    )
            )
            .shadow(color: glowColor.opacity(glowRadius > 0 ? 0.3 : 0), radius: glowRadius)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 16, borderColor: Color = Theme.cardBorderColor, glowColor: Color = .clear, glowRadius: CGFloat = 0) -> some View {
        self.modifier(GlassCardModifier(cornerRadius: cornerRadius, borderColor: borderColor, glowColor: glowColor, glowRadius: glowRadius))
    }
}

struct GlowEffect: ViewModifier {
    var color: Color
    var radius: CGFloat = 8
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.5), radius: radius)
            .shadow(color: color.opacity(0.3), radius: radius / 2)
    }
}

extension View {
    func glowing(color: Color, radius: CGFloat = 8) -> some View {
        self.modifier(GlowEffect(color: color, radius: radius))
    }
}

struct CircularProgressView: View {
    var progress: Double
    var gradient: LinearGradient
    var trackColor: Color = Color.white.opacity(0.05)
    var lineWidth: CGFloat = 12
    var label: String = ""
    var subLabel: String = ""

    var body: some View {
        ZStack {
            Circle()
                .stroke(trackColor, lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0.0, to: CGFloat(min(self.progress, 1.0)))
                .stroke(gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(Angle(degrees: -90))
                .animation(.easeOut(duration: 0.8), value: progress)
            
            VStack(spacing: 2) {
                Text(label)
                    .font(.system(.title3, design: .rounded))
                    .bold()
                    .foregroundColor(.white)
                if !subLabel.isEmpty {
                    Text(subLabel)
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(Theme.secondaryTextColor)
                }
            }
        }
    }
}
