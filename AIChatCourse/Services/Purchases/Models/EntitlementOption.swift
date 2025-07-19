//
//  EntitlementOption.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 19/7/25.
//

import Foundation

enum EntitlementOption: Codable, CaseIterable {
  case yearly // paid option, need to create in AppStoreConnect and add to PurchaseConfiguration
  
  var productId: String {
    switch self {
    case .yearly:
      return ""  // paid option, need to create in AppStoreConnect and add to PurchaseConfiguration then copy ID to string
    }
  }
  
  static var allProductIds: [String] {
    EntitlementOption.allCases.map({ $0.productId })
  }
}
