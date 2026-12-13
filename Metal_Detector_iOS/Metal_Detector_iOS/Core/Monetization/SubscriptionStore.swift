//
//  SubscriptionStore.swift
//  Metal_Detector_iOS
//

import Observation

/// Manages Pro entitlement state and StoreKit 2 purchase flows.
@Observable
final class SubscriptionStore {
    private(set) var isPro = false

    func refreshEntitlements() async {
        // StoreKit 2 Transaction.currentEntitlements integration goes here.
    }

    func restorePurchases() async {
        // StoreKit 2 AppStore.sync() integration goes here.
    }
}
