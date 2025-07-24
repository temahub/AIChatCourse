//
//  PurchasedEntitlement+RevenueCat.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 24/7/25.
//

import Foundation
import RevenueCat

// [String: EntitlementInfo]
extension Dictionary where Key == String, Value == EntitlementInfo {
  func asPurchasedEntitlements() -> [PurchasedEntitlement] {
    map({ PurchasedEntitlement(entitlement: $0.value) })
  }
}

extension PurchasedEntitlement {
  init(entitlement: EntitlementInfo) {
    self.init(
      id: UUID().uuidString,
      productId: entitlement.productIdentifier,
      expirationDate: entitlement.expirationDate,
      isActive: entitlement.isActive,
      originalPurchaseDate: entitlement.originalPurchaseDate,
      latestPurchaseDate: entitlement.latestPurchaseDate,
      ownershipType: EntitlementOwnershipOption(type: entitlement.ownershipType),
      isSandbox: entitlement.isSandbox,
      isVerified: entitlement.verification.isVerified
    )
  }
}

extension EntitlementOwnershipOption {
  init(type: PurchaseOwnershipType) {
    switch type {
    case .purchased:
      self = .purchased
    case .familyShared:
      self = .familyShared
    case .unknown:
      self = .unknown
    }
  }
}
