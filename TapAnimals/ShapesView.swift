import SwiftUI

// MARK: - Model

private struct ShapeItem: Identifiable {
    let id = UUID()
    let name: String
    let emoji: String          // decorative emoji shown alongside shape
    let color: Color
    let textColor: Color
    let sides: Int             // 0 = circle, 1 = heart, else polygon
}

private let shapeItems: [ShapeItem] = [
    ShapeItem(name: "Circle",    emoji: "🌞", color: Color(red: 1.0,  green: 0.80, blue: 0.20), textColor: .white,                                  sides: 0),
    ShapeItem(name: "Square",    emoji: "🟥", color: Color(red: 0.92, green: 0.25, blue: 0.25), textColor: .white,                                  sides: 4),
    ShapeItem(name: "Triangle",  emoji: "🔺", color: Color(red: 0.25, green: 0.72, blue: 0.45), textColor: .white,                                  sides: 3),
    ShapeItem(name: "Star",      emoji: "⭐️", color: Color(red: 0.55, green: 0.25, blue: 0.88), textColor: .white,                                  sides: 5),
    ShapeItem(name: "Rectangle", emoji: "🟦", color: Color(red: 0.20, green: 0.52, blue: 0.92), textColor: .white,                                  sides: -4),
    ShapeItem(name: "Oval",      emoji: "🥚", color: Color(red: 1.0,  green: 0.60, blue: 0.75), textColor: Color(red: 0.5, green: 0.1, blue: 0.3), sides: -1),
    ShapeItem(name: "Diamond",   emoji: "💎", color: Color(red: 0.10, green: 0.72, blue: 0.88), textColor: .white,                                  sides: -2),
    ShapeItem(name: "Hexagon",   emoji: "🐝", color: Color(red: 1.0,  green: 0.75, blue: 0.10), textColor: Color(red: 0.5, green: 0.3, blue: 0.0), sides: 6),
]

// MARK: - Shape drawing helpers

private struct PolygonShape: Shape {
    let sides: Int
    func path(in rect: CGRect) -> Path {
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2 * 0.85
        let angleOffset = -CGFloat.pi / 2
        var path = Path()
        for i in 0..<sides {
            let angle = angleOffset + 2 * .pi * CGFloat(i) / CGFloat(sides)
            let pt = CGPoint(x: centre.x + r * cos(angle), y: centre.y + r * sin(angle))
            i == 0 ? path.move(to: pt) : path.addLine(to: pt)
        }
        path.closeSubpath()
        return path
    }
}

private struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2 * 0.85
        let inner = outer * 0.40
        var path = Path()
        for i in 0..<10 {
            let angle = -CGFloat.pi / 2 + CGFloat(i) * .pi / 5
            let r = i % 2 == 0 ? outer : inner
            let pt = CGPoint(x: centre.x + r * cos(angle), y: centre.y + r * sin(angle))
            i == 0 ? path.move(to: pt) : path.addLine(to: pt)
        }
        path.closeSubpath()
        return path
    }
}

private struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY + 4))
        path.addLine(to: CGPoint(x: rect.maxX - 4, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - 4))
        path.addLine(to: CGPoint(x: rect.minX + 4, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Card

private struct ShapeCardView: View {
    let item: ShapeItem
    var onTap: () -> Void = {}
    @State private var scale: CGFloat = 1.0
    @State private var shapeScale: CGFloat = 0.7
    @State private var showName: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(item.color)
                .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 3)

            VStack(spacing: 8) {
                // Shape drawing
                GeometryReader { geo in
                    let size = min(geo.size.width, geo.size.height) * 0.70
                    ZStack {
                        shapeView(size: size)
                            .scaleEffect(shapeScale)
                            .animation(.spring(response: 0.35, dampingFraction: 0.5), value: shapeScale)

                        Text(item.emoji)
                            .font(.system(size: size * 0.28))
                            .opacity(0.55)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .aspectRatio(1, contentMode: .fit)
                .padding(.top, 8)

                Text(item.name)
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundColor(item.textColor)
                    .opacity(showName ? 1.0 : 0.75)
                    .scaleEffect(showName ? 1.15 : 1.0)
                    .animation(.spring(response: 0.25, dampingFraction: 0.5), value: showName)
                    .padding(.bottom, 10)
            }
        }
        .scaleEffect(scale)
        .animation(.spring(response: 0.3, dampingFraction: 0.45), value: scale)
        .onTapGesture { handleTap() }
    }

    @ViewBuilder
    private func shapeView(size: CGFloat) -> some View {
        let fill = item.textColor.opacity(0.9)
        switch item.sides {
        case 0:  // circle
            Circle().fill(fill).frame(width: size, height: size)
        case -1: // oval
            Ellipse().fill(fill).frame(width: size * 1.35, height: size * 0.85)
        case -2: // diamond
            DiamondShape().fill(fill).frame(width: size, height: size)
        case -4: // rectangle
            RoundedRectangle(cornerRadius: 6).fill(fill).frame(width: size * 1.5, height: size * 0.75)
        case 5:  // star
            StarShape().fill(fill).frame(width: size, height: size)
        default: // polygon (3,4,6 sides)
            PolygonShape(sides: item.sides).fill(fill).frame(width: size, height: size)
        }
    }

    private func handleTap() {
        onTap()
        HapticManager.shared.impact(.medium)
        SoundManager.shared.speak("This is a \(item.name)!")
        scale = 1.10
        shapeScale = 1.15
        showName = true
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(240))
            scale = 1.0
            shapeScale = 1.0
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(1400))
            showName = false
        }
    }
}

// MARK: - Locked overlay

private struct ShapesLockedView: View {
    let onUnlock: () -> Void
    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 18) {
                Text("🔷")
                    .font(.system(size: 64))
                Text("Shapes is Premium")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("Unlock to explore circles, stars,\nhexagons and more!")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Button(action: onUnlock) {
                    Text("Unlock Full Learning Pack")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(Color(red: 1.0, green: 0.45, blue: 0.05))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.white)
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
                }
                .padding(.horizontal, 36)
                .padding(.top, 6)
            }
        }
    }
}

// MARK: - Main View

struct ShapesView: View {
    @ObservedObject var store: StoreKitManager
    @Binding var showPaywall: Bool

    @AppStorage("shapesTapCount") private var tapCount: Int = 0
    private static let freeTapLimit = 3

    private var isLocked: Bool {
        !store.isUnlocked && tapCount >= Self.freeTapLimit
    }

    let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.85, green: 0.95, blue: 1.0),
                    Color(red: 0.45, green: 0.70, blue: 0.95)
                ]),
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("Shapes")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.top, 60)
                    .padding(.bottom, 4)

                Text("Tap each shape to learn its name!")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.bottom, 18)

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(shapeItems) { item in
                            ShapeCardView(item: item, onTap: {
                                if !store.isUnlocked { tapCount += 1 }
                            })
                            .aspectRatio(1.0, contentMode: .fit)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 32)
                }
            }

            if isLocked {
                ShapesLockedView { showPaywall = true }
            }
        }
    }
}

#Preview {
    ShapesView(store: StoreKitManager.shared, showPaywall: .constant(false))
}
