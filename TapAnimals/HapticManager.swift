import UIKit

/// Manages UIImpactFeedbackGenerators so they can be prepared ahead of the
/// actual tap, giving the Taptic Engine time to warm up and fire with minimal
/// latency — important for snappy toddler interactions.
///
/// Usage:  HapticManager.shared.prepare(.medium)   // call on card appear
///         HapticManager.shared.impact(.medium)    // call on tap
@MainActor
final class HapticManager {

    static let shared = HapticManager()
    private init() {}

    // Cache one generator per style so we're not allocating on every tap.
    private var generators: [UIImpactFeedbackGenerator.FeedbackStyle: UIImpactFeedbackGenerator] = [:]

    // MARK: - Public API

    /// Pre-warms the Taptic Engine for `style`. Call this when the card
    /// appears (e.g. .onAppear) so the engine is ready by the time a tap lands.
    func prepare(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        generator(for: style).prepare()
    }

    /// Fires the haptic. Call `prepare(_:)` before this for best latency.
    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        generator(for: style).impactOccurred()
        // Re-prepare immediately so the next tap is equally snappy.
        generator(for: style).prepare()
    }

    // MARK: - Private

    private func generator(
        for style: UIImpactFeedbackGenerator.FeedbackStyle
    ) -> UIImpactFeedbackGenerator {
        if let existing = generators[style] { return existing }
        let g = UIImpactFeedbackGenerator(style: style)
        generators[style] = g
        return g
    }
}
