//
//  AuthManager.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 15/5/25.
//

import Foundation

@MainActor
@Observable
class AuthManager {
  private let service: AuthService
  private let logManager: LogManager?
  private(set) var auth: UserAuthInfo?
  private var taskListener: Task<Void, Error>?
  
  init(service: AuthService, logManager: LogManager? = nil) {
    self.service = service
    self.logManager = logManager
    self.auth = service.getAuthenticatedUser()
    self.addAuthListener()
  }
  
  private func addAuthListener() {
    // Attach new listener
    taskListener?.cancel()
    logManager?.trackEvent(event: Event.authListenerStart)
    
    taskListener = Task {
      for await value in service.addAuthenticatedUserListener() {
        self.auth = value
        logManager?.trackEvent(event: Event.authListenerSuccess(user: value))
        
        if let value {
          logManager?.identifyUser(userId: value.uid, name: nil, email: value.email)
          logManager?.addUserProperties(dict: value.eventParameters, isHighPriority: true)
          logManager?.addUserProperties(dict: Utilities.eventParameters, isHighPriority: false)
        }
      }
    }
  }
  
  func getAuthId() throws -> String {
    guard let uid = auth?.uid else {
      throw AuthError.notSignedIn
    }
    
    return uid
  }
  
  func signInAnonymously() async throws -> (user: UserAuthInfo, isNewUser: Bool) {
    try await service.signInAnonymously()
  }
  
  /// Works with paid Apple Developer Account
  func signInApple() async throws -> (user: UserAuthInfo, isNewUser: Bool) {
    try await service.signInApple()
  }
  
  func signOut() throws {
    logManager?.trackEvent(event: Event.signOutStart)
    
    try service.signOut()
    auth = nil
    logManager?.trackEvent(event: Event.signOutSuccess)
  }
  
  func deleteAccount() async throws {
    logManager?.trackEvent(event: Event.deleteAccountStart)
    
    try await service.deleteAccount()
    auth = nil
    logManager?.trackEvent(event: Event.deleteAccountSuccess)
  }
  
  enum AuthError: LocalizedError {
    case notSignedIn
  }
}

private extension AuthManager {
  private enum Event: LoggableEvent {
    case authListenerStart
    case authListenerSuccess(user: UserAuthInfo?)
    
    case signOutStart
    case signOutSuccess
    
    case deleteAccountStart
    case deleteAccountSuccess
    
    var eventName: String {
      switch self {
      case .authListenerStart:        return "AuthManager_AuthListener_Start"
      case .authListenerSuccess:      return "AuthManager_AuthListener_Success"
      
      case .signOutStart:             return "AuthManager_SignOut_Start"
      case .signOutSuccess:           return "AuthManager_SignOut_Success"
      
      case .deleteAccountStart:       return "AuthManager_DeleteAccount_Start"
      case .deleteAccountSuccess:     return "AuthManager_DeleteAccount_Success"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .authListenerSuccess(user: let user):
        return user?.eventParameters
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      default:
        return .analytic
      }
    }
  }
}
