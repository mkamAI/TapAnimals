import StoreKit
import SwiftUI

// MARK: - Store errors

enum StoreError: Error {
    case failedVerification
}

// MARK: - StoreKitManager

@MainActor
final class StoreKitManager: ObservableObject {

    static let shared = StoreKitManager()

    /// The non-consumable product ID registered in App Store Connect.
    static let unlockProductID = "com.mkampli.tapanimals.unlock"

    @Published var isUnlocked: Bool = false
    @Published var product: Product?
    @Published var isPurchasing: Bool = false
    @Published var errorMessage: String?

    private var updateListenerTask: Task<Void, Error>?

    private init() {
        updateListenerTask = listenForTransactions()
        Task {
            await loadProducts()
            await refreshPurchaseStatus()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Load products from App Store Connect

    func loadProducts() async {
        do {
            let products = try await Product.products(for: [StoreKitManager.unlockProductID])
            product = products.first
        } catch {
            print("[StoreKit] Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase() async {
        guard let product else {
            errorMessage = "Product unavailable. Check your connection and try again."
            return
        }
        isPurchasing = true
        errorMessage = nil
        defer { isPurchasing = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await refreshPurchaseStatus()
                await transaction.finish()
            case .userCancelled:
                break
            case .pending:
                errorMessage = "Purchase is pending approval."
            @unknown default:
                break
            }
        } catch {
            errorMessage = "Purchase failed. Please try again."
            print("[StoreKit] Purchase error: \(error)")
        }
    }

    // MARK: - Restore

    func restore() async {
        do {
            try await AppStore.sync()
            await refreshPurchaseStatus()
        } catch {
            errorMessage = "Restore failed. Please try again."
            print("[StoreKit] Restore error: \(error)")
        }
    }

    // MARK: - Check current entitlements

    func refreshPurchaseStatus() async {
        var found = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == StoreKitManager.unlockProductID,
               transaction.revocationDate == nil {
                found = true
                break
            }
        }
        isUnlocked = found
    }

    // MARK: - Listen for background transaction updates

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                do {
                    let transaction = try self.checkVerified(result)
                    await self.refreshPurchaseStatus()
                    await transaction.finish()
                } catch {
                    print("[StoreKit] Transaction update error: \(error)")
                }
            }
        }
    }

    // MARK: - Verify transactions

    private nonisolated func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let value):
            return value
        }
    }
}
