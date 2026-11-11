import SwiftUI
import WebKit

// MARK: - Model

struct Rhyme: Identifiable {
    let id = UUID()
    let title: String
    let emoji: String
    let topColor: Color
    let bottomColor: Color
    /// YouTube video ID — the part after ?v= in the URL.
    /// e.g. https://www.youtube.com/watch?v=dLZClFexUrI  →  "dLZClFexUrI"
    let youtubeVideoID: String
}

// MARK: - Rhyme catalogue
// 👉 Replace youtubeVideoID with your preferred video for each rhyme.

private let allRhymes: [Rhyme] = [
    Rhyme(
        title: "Old MacDonald",
        emoji: "🚜",
        topColor: Color(red: 1.0,  green: 0.80, blue: 0.20),
        bottomColor: Color(red: 0.85, green: 0.50, blue: 0.05),
        youtubeVideoID: "_6HzoUcx3eo"   // Super Simple Songs – Old MacDonald Had a Farm (2018)
    ),
    Rhyme(
        title: "Twinkle Twinkle",
        emoji: "⭐️",
        topColor: Color(red: 0.18, green: 0.15, blue: 0.55),
        bottomColor: Color(red: 0.05, green: 0.05, blue: 0.30),
        youtubeVideoID: "yCjJyiqpAuU"   // Super Simple Songs – Twinkle Twinkle Little Star
    ),
    Rhyme(
        title: "Baa Baa Black Sheep",
        emoji: "🐑",
        topColor: Color(red: 0.30, green: 0.65, blue: 0.35),
        bottomColor: Color(red: 0.10, green: 0.40, blue: 0.18),
        youtubeVideoID: "wpl65ncjH-s"   // Super Simple Songs – Baa Baa Black Sheep (2024)
    ),
    Rhyme(
        title: "Row Your Boat",
        emoji: "🚣",
        topColor: Color(red: 0.10, green: 0.55, blue: 0.88),
        bottomColor: Color(red: 0.02, green: 0.25, blue: 0.60),
        youtubeVideoID: "7otAJa3jui8"   // Super Simple Songs – Row Row Row Your Boat
    ),
    Rhyme(
        title: "Mary Had a Lamb",
        emoji: "🐑",
        topColor: Color(red: 1.0,  green: 0.78, blue: 0.85),
        bottomColor: Color(red: 0.88, green: 0.45, blue: 0.62),
        youtubeVideoID: "YE7PiTwhTQk"   // Super Simple Songs – Mary Had a Little Lamb
    ),
    Rhyme(
        title: "Wheels on the Bus",
        emoji: "🚌",
        topColor: Color(red: 1.0,  green: 0.65, blue: 0.10),
        bottomColor: Color(red: 0.85, green: 0.35, blue: 0.00),
        youtubeVideoID: "3h50Bnmgsbc"   // Super Simple Songs – Wheels on the Bus (Noodle & Pals)
    ),
]

// MARK: - YouTube Player (WKWebView)

struct YouTubePlayerView: UIViewRepresentable {
    let videoID: String

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.backgroundColor = .black
        webView.isOpaque = true
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let html = """
        <!DOCTYPE html>
        <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
          <style>
            * { margin: 0; padding: 0; background: #000; }
            html, body { width: 100%; height: 100%; overflow: hidden; }
            iframe { width: 100%; height: 100%; border: none; }
          </style>
        </head>
        <body>
          <iframe
            src="https://www.youtube.com/embed/\(videoID)?autoplay=1&playsinline=1&rel=0&modestbranding=1&fs=0"
            allow="autoplay; encrypted-media"
            allowfullscreen>
          </iframe>
        </body>
        </html>
        """
        uiView.loadHTMLString(html, baseURL: URL(string: "https://www.youtube.com"))
    }
}

// MARK: - Video Player Screen

struct RhymePlayerView: View {
    let rhyme: Rhyme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.down.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white.opacity(0.80))
                    }
                    Spacer()
                    Text("\(rhyme.emoji) \(rhyme.title)")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    // balance
                    Image(systemName: "chevron.down.circle.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 56)
                .padding(.bottom, 12)

                // YouTube player — fills remaining space
                YouTubePlayerView(videoID: rhyme.youtubeVideoID)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 0)

                Spacer()
            }
        }
    }
}

// MARK: - Rhyme Card

private struct RhymeCard: View {
    let rhyme: Rhyme

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [rhyme.topColor, rhyme.bottomColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)

            VStack(spacing: 8) {
                Text(rhyme.emoji)
                    .font(.system(size: 50))
                Text(rhyme.title)
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.white.opacity(0.80))
            }
            .padding(12)
        }
    }
}

// MARK: - Locked overlay

private struct RhymesLockedView: View {
    let onUnlock: () -> Void
    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 18) {
                Text("🎵")
                    .font(.system(size: 64))
                Text("Rhymes is Premium")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("Sing along to classic nursery rhymes\nwith real YouTube videos!")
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

// MARK: - Main Rhymes View

struct RhymesView: View {
    @ObservedObject var store: StoreKitManager
    @Binding var showPaywall: Bool

    @State private var selectedRhyme: Rhyme? = nil

    let columns = [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)]

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.98, green: 0.88, blue: 1.0),
                    Color(red: 0.78, green: 0.55, blue: 0.95)
                ]),
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("Rhymes")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.top, 60)
                    .padding(.bottom, 4)

                Text("Tap a rhyme and sing along!")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.bottom, 20)

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(allRhymes) { rhyme in
                            RhymeCard(rhyme: rhyme)
                                .aspectRatio(1.0, contentMode: .fit)
                                .onTapGesture {
                                    HapticManager.shared.impact(.light)
                                    selectedRhyme = rhyme
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
                }
            }

            // Premium gate
            if !store.isUnlocked {
                RhymesLockedView { showPaywall = true }
            }
        }
        .fullScreenCover(item: $selectedRhyme) { rhyme in
            RhymePlayerView(rhyme: rhyme)
        }
    }
}

#Preview {
    RhymesView(store: StoreKitManager.shared, showPaywall: .constant(false))
}
