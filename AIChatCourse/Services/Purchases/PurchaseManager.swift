//
//  PurchaseManager.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 15/7/25.
//

import Foundation

protocol PurchaseService: Sendable {
  func listenForTransactions(onTransactionsUpdated: @Sendable ([PurchasedEntitlement]) async -> Void) async
  func getUserEntitlements() async throws -> [PurchasedEntitlement]
  func getProducts(productIds: [String]) async throws -> [AnyProduct]
  func restorePurchase() async throws -> [PurchasedEntitlement]
  func purchaseProduct(productId: String) async throws -> [PurchasedEntitlement]
  func logIn(userID: String) async throws -> [PurchasedEntitlement]
  func updateProfileAttributes(attributes: PurchaseProfileAttributes) async throws
  func logOut() async throws
}

struct MockPurchaseService: PurchaseService {
  let activeEntitlements: [PurchasedEntitlement]
  
  init(activeEntitlements: [PurchasedEntitlement] = []) {
    self.activeEntitlements = activeEntitlements
  }
  
  func listenForTransactions(onTransactionsUpdated: ([PurchasedEntitlement]) async -> Void) async {
    await onTransactionsUpdated(activeEntitlements)
  }
  
  func getUserEntitlements() async throws -> [PurchasedEntitlement] {
    activeEntitlements
  }
  
  func getProducts(productIds: [String]) async throws -> [AnyProduct] {
    AnyProduct.mocks.filter { product in
      return productIds.contains(product.id)
    }
  }
  
  func restorePurchase() async throws -> [PurchasedEntitlement] {
    activeEntitlements
  }
  
  func purchaseProduct(productId: String) async throws -> [PurchasedEntitlement] {
    activeEntitlements
  }
  
  func logIn(userID: String) async throws -> [PurchasedEntitlement] {
    activeEntitlements
  }
  
  func updateProfileAttributes(attributes: PurchaseProfileAttributes) async throws {
    
  }
  
  func logOut() async throws {
    
  }
}

import StoreKit
struct StoreKitPurchaseService: PurchaseService {
  func listenForTransactions(onTransactionsUpdated: ([PurchasedEntitlement]) async -> Void) async {
    for await update in StoreKit.Transaction.updates {
      if let transaction = try? update.payloadValue {
        await transaction.finish()
        
        if let entitlements = try? await getUserEntitlements() {
          await onTransactionsUpdated(entitlements)
        }
      }
    }
  }
  
  func getUserEntitlements() async throws -> [PurchasedEntitlement] {
    var activeTransactions: [PurchasedEntitlement] = []
    
    for await verificationResult in StoreKit.Transaction.currentEntitlements {
      switch verificationResult {
      case .verified(let transaction):
        let isActive: Bool
        if let expirationDate = transaction.expirationDate {
          isActive = expirationDate >= Date.now
        } else {
          isActive = transaction.revocationDate == nil
        }
        
        activeTransactions.append(
          PurchasedEntitlement(
            id: UUID().uuidString,
            productId: transaction.productID,
            expirationDate: transaction.expirationDate,
            isActive: isActive,
            originalPurchaseDate: transaction.originalPurchaseDate,
            latestPurchaseDate: transaction.purchaseDate,
            ownershipType: EntitlementOwnershipOption(type: transaction.ownershipType),
            isSandbox: transaction.environment == .sandbox,
            isVerified: true
          )
        )
      case .unverified:
        break
      }
    }
    
    return activeTransactions
  }
  
  func getProducts(productIds: [String]) async throws -> [AnyProduct] {
    let products = try await Product.products(for: productIds)
    return products.compactMap({ AnyProduct(storeKitProduct: $0) })
  }
  
  func restorePurchase() async throws -> [PurchasedEntitlement] {
    try await AppStore.sync()
    return try await getUserEntitlements()
  }
  
  func purchaseProduct(productId: String) async throws -> [PurchasedEntitlement] {
    let products = try await Product.products(for: [productId])
    
    guard let product = products.first else { throw PurchaseError.productNotFound }
    
    let result = try await product.purchase()
    
    switch result {
    case .success(let verificationResult):
      let transaction = try verificationResult.payloadValue
      await transaction.finish()
      
      return try await getUserEntitlements()
    case .userCancelled:
      throw PurchaseError.userCancelledPurchase
    default:
      throw PurchaseError.failedToPurchase
    }
  }
  
  func logIn(userID: String) async throws -> [PurchasedEntitlement] {
    // StoreKit does not require user profile / log in
    try await getUserEntitlements()
  }
  
  func updateProfileAttributes(attributes: PurchaseProfileAttributes) async throws {
    // StoreKit does not require user profile / log in
  }
  
  func logOut() async throws {
    // StoreKit does not require user profile / log in
  }
}

enum PurchaseError: LocalizedError {
  case productNotFound, userCancelledPurchase, failedToPurchase
}

import RevenueCat
struct RevenueCatPurchaseService: PurchaseService {
  
  init(apiKey: String, logLevel: LogLevel = .warn) {
    Purchases.configure(withAPIKey: apiKey)
    Purchases.logLevel = logLevel
    Purchases.shared.attribution.collectDeviceIdentifiers()
  }
  
  func listenForTransactions(onTransactionsUpdated: @Sendable ([PurchasedEntitlement]) async -> Void) async {
    for await customerInfo in Purchases.shared.customerInfoStream {
      let entitlements = customerInfo.entitlements.all.asPurchasedEntitlements()
      await onTransactionsUpdated(entitlements)
    }
  }
  
  func getUserEntitlements() async throws -> [PurchasedEntitlement] {
    let customerInfo = try await Purchases.shared.customerInfo()
    let entitlements = customerInfo.entitlements.all.asPurchasedEntitlements()
    return entitlements
  }
  
  func getProducts(productIds: [String]) async throws -> [AnyProduct] {
    let products = await Purchases.shared.products(productIds)
    return products.map({ AnyProduct(revenueCatProduct: $0) })
  }
  
  func restorePurchase() async throws -> [PurchasedEntitlement] {
    let customerInfo = try await Purchases.shared.restorePurchases()
    let entitlements = customerInfo.entitlements.all.asPurchasedEntitlements()
    return entitlements
  }
  
  func purchaseProduct(productId: String) async throws -> [PurchasedEntitlement] {
    let products = await Purchases.shared.products([productId])
    guard let product = products.first else { throw PurchaseError.productNotFound }
    let result = try await Purchases.shared.purchase(product: product)
    
    let customerInfo = result.customerInfo
    let entitlements = customerInfo.entitlements.all.asPurchasedEntitlements()
    return entitlements
  }
  
  func logIn(userID: String) async throws -> [PurchasedEntitlement] {
    let (customerInfo, _) = try await Purchases.shared.logIn(userID)
    let entitlements = customerInfo.entitlements.all.asPurchasedEntitlements()
    return entitlements
  }
  
  func updateProfileAttributes(attributes: PurchaseProfileAttributes) async throws {
    if let email = attributes.email {
      Purchases.shared.attribution.setEmail(email)
    }
    
    if let firebaseAppInstanceId = attributes.firebaseAppInstanceId {
      Purchases.shared.attribution.setFirebaseAppInstanceID(firebaseAppInstanceId)
    }
    
    if let mixpanelDistinctId = attributes.mixpanelDistinctId {
      Purchases.shared.attribution.setMixpanelDistinctID(mixpanelDistinctId)
    }
  }
  
  func logOut() async throws {
    _ = try await Purchases.shared.logOut()
  }
}

struct PurchaseProfileAttributes {
  let email: String?
  let firebaseAppInstanceId: String?
  let mixpanelDistinctId: String?
  
  init(email: String? = nil, firebaseAppInstanceId: String? = nil, mixpanelDistinctId: String? = nil) {
    self.email = email
    self.firebaseAppInstanceId = firebaseAppInstanceId
    self.mixpanelDistinctId = mixpanelDistinctId
  }
}

@MainActor
@Observable
class PurchaseManager {
  private let service: PurchaseService
  private let logManager: LogManager?
  
  /// User's purchased entitlements, sorted by most recent
  private(set) var entitlements: [PurchasedEntitlement] = []
  private(set) var listener: Task<Void, Error>?
  
  init(service: PurchaseService, logManager: LogManager? = nil) {
    self.service = service
    self.logManager = logManager
    self.configure()
  }
  
  private func configure() {
    Task {
      if let entitlements = try? await service.getUserEntitlements() {
        updateActiveEntitlements(entitlements: entitlements)
      }
    }
    
    listener?.cancel()
    listener = Task {
      await service.listenForTransactions { entitlements in
        await updateActiveEntitlements(entitlements: entitlements)
      }
    }
  }
  
  private func updateActiveEntitlements(entitlements: [PurchasedEntitlement]) {
    self.entitlements = entitlements.sortedByKeyPath(keyPath: \.expirationDateCalc, ascending: false)
    
    logManager?.addUserProperties(dict: entitlements.eventParameters, isHighPriority: false)
  }
  
  func getProducts(productIds: [String]) async throws -> [AnyProduct] {
    logManager?.trackEvent(event: Event.getProductsStart)
    
    do {
      let products = try await service.getProducts(productIds: productIds)
      logManager?.trackEvent(event: Event.getProductsSuccess(poducts: products))
      return products
    } catch {
      logManager?.trackEvent(event: Event.getProductsFail(error: error))
      throw error
    }
  }
  
  func restorePurchase() async throws -> [PurchasedEntitlement] {
    logManager?.trackEvent(event: Event.restorePurchaseStart)
    
    do {
      let entitlements = try await service.restorePurchase()
      logManager?.trackEvent(event: Event.restorePurchaseSuccess(entitlements: entitlements))
      updateActiveEntitlements(entitlements: entitlements)  // using this line because of the bug in appstore
      return entitlements
    } catch {
      logManager?.trackEvent(event: Event.restorePurchaseFail(error: error))
      throw error
    }
  }
  
  func purchaseProduct(productId: String) async throws -> [PurchasedEntitlement] {
    logManager?.trackEvent(event: Event.purchaseStart)
    
    do {
      let entitlements = try await service.purchaseProduct(productId: productId)
      logManager?.trackEvent(event: Event.purchaseSuccess(entitlements: entitlements))
      updateActiveEntitlements(entitlements: entitlements)  // using this line because of the bug in appstore
      return entitlements
    } catch {
      logManager?.trackEvent(event: Event.purchaseFail(error: error))
      throw error
    }
  }
  
  @discardableResult
  func logIn(userID: String, attributes: PurchaseProfileAttributes? = nil) async throws -> [PurchasedEntitlement] {
    logManager?.trackEvent(event: Event.logInStart)
    
    do {
      let entitlements = try await service.logIn(userID: userID)
      logManager?.trackEvent(event: Event.logInSuccess(entitlements: entitlements))
      updateActiveEntitlements(entitlements: entitlements)  // using this line because of the bug in appstore
      
      if let attributes {
        try await updateProfileAttributes(attributes: attributes)
      }
      
      return entitlements
    } catch {
      logManager?.trackEvent(event: Event.logInFail(error: error))
      throw error
    }
  }
  
  func updateProfileAttributes(attributes: PurchaseProfileAttributes) async throws {
    try await service.updateProfileAttributes(attributes: attributes)
  }
  
  func logOut() async throws {
    do {
      try await service.logOut()
      entitlements.removeAll()
      configure()
      
      logManager?.trackEvent(event: Event.logOutSuccess)
    } catch {
      logManager?.trackEvent(event: Event.logOutFail(error: error))
      throw error
    }
  }
}

extension PurchaseManager {
  private enum Event: LoggableEvent {
    case purchaseStart
    case purchaseSuccess(entitlements: [PurchasedEntitlement])
    case purchaseFail(error: Error)
    
    case restorePurchaseStart
    case restorePurchaseSuccess(entitlements: [PurchasedEntitlement])
    case restorePurchaseFail(error: Error)
    
    case getProductsStart
    case getProductsSuccess(poducts: [AnyProduct])
    case getProductsFail(error: Error)
    
    case logInStart
    case logInSuccess(entitlements: [PurchasedEntitlement])
    case logInFail(error: Error)
    case logOutSuccess
    case logOutFail(error: Error)
    
    var eventName: String {
      switch self {
      case .purchaseStart:              return "PurMan_Purchase_Start"
      case .purchaseSuccess:            return "PurMan_Purchase_Success"
      case .purchaseFail:               return "PurMan_Purchase_Fail"
      
      case .restorePurchaseStart:       return "PurMan_Restore_Start"
      case .restorePurchaseSuccess:     return "PurMan_Restore_Success"
      case .restorePurchaseFail:        return "PurMan_Restore_Fail"
      
      case .getProductsStart:           return "PurMan_GetProducts_Start"
      case .getProductsSuccess:         return "PurMan_GetProducts_Success"
      case .getProductsFail:            return "PurMan_GetProducts_Fail"
        
      case .logInStart:                 return "PurMan_LogIn_Start"
      case .logInSuccess:               return "PurMan_LogIn_Success"
      case .logInFail:                  return "PurMan_LogIn_Fail"
      case .logOutSuccess:              return "PurMan_LogOut_Success"
      case .logOutFail:                 return "PurMan_LogOut_Fail"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .purchaseSuccess(entitlements: let entitlemens), .restorePurchaseSuccess(entitlements: let entitlemens),
          .logInSuccess(entitlements: let entitlemens):
        return entitlemens.eventParameters
      case .getProductsSuccess(poducts: let products):
        return products.eventParameters
      case .purchaseFail(error: let error), .restorePurchaseFail(error: let error), .getProductsFail(error: let error),
          .logInFail(error: let error), .logOutFail(error: let error):
        return error.eventParameters
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      case .purchaseFail, .restorePurchaseFail, .getProductsFail, .logInFail, .logOutFail:
        return .severe
      default:
        return .analytic
      }
    }
  }
}
