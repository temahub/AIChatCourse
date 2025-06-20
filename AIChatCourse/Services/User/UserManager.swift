//
//  UserManager.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 15/5/25.
//

import Foundation

@MainActor
@Observable
class UserManager {
  private let remote: RemoteUserService
  private let local: LocalUserPersistence
  private let logManager: LogManager?
  
  private(set) var currentUser: UserModel?
  private var userListener: Task<Void, Error>?
  
  init(services: UserServices, logManager: LogManager? = nil) {
    self.remote = services.remote
    self.local = services.local
    self.logManager = logManager
    self.currentUser = local.getCurrentUser()
    print("LOADED CURRENT USER ON LAUNCH: \(currentUser?.userId ?? "")")
    print(NSHomeDirectory())
  }
  
  func logIn(auth: UserAuthInfo, isNewUser: Bool) async throws {
    let creationVersion = isNewUser ? Utilities.appVersion : nil
    let user = UserModel(auth: auth, creationVersion: creationVersion)
    logManager?.trackEvent(event: Event.logInStart(user: user))
    
    try await remote.saveUser(user: user)
    logManager?.trackEvent(event: Event.logInSuccess(user: user))
    addCurrentUserListener(userId: auth.uid)
  }
  
  private func addCurrentUserListener(userId: String) {
    // Attach new listener
    userListener?.cancel()
    logManager?.trackEvent(event: Event.userListenerStart)
    userListener = Task {
      do {
        for try await value in remote.streamUser(userId: userId) {
          self.currentUser = value
          logManager?.trackEvent(event: Event.userListenerSuccess(user: value))
          logManager?.addUserProperties(dict: value.eventParameters, isHighPriority: true)
          
          self.saveCurrentUserLocal()
        }
      } catch {
        logManager?.trackEvent(event: Event.userListenerFail(error: error))
      }
    }
  }
  
  private func saveCurrentUserLocal() {
    logManager?.trackEvent(event: Event.saveLocalStart(user: currentUser))
    
    Task {
      do {
        try local.saveCurrentUser(user: currentUser)
        logManager?.trackEvent(event: Event.saveLocalSuccess(user: currentUser))
      } catch {
        logManager?.trackEvent(event: Event.saveLocalFail(error: error))
      }
    }
  }
  
  func markOnboardingCompleteForCurrentUser(profileColorHex: String) async throws {
    let uid = try currentUserId()
    try await remote.markOnboardingCompleted(userId: uid, profileColorHex: profileColorHex)
  }
  
  func signOut() {
    userListener?.cancel()
    currentUser = nil
  }
  
  func deleteCurrentUser() async throws {
    let uid = try currentUserId()
    try await remote.deleteUser(userId: uid)
    signOut()
  }
  
  private func currentUserId() throws -> String {
    guard let uid = currentUser?.userId else {
      throw UserManagerError.noUserId
    }
    return uid
  }
  
  enum UserManagerError: LocalizedError {
    case noUserId
  }
}

private extension UserManager {
  private enum Event: LoggableEvent {
    case logInStart(user: UserModel?)
    case logInSuccess(user: UserModel?)
    
    case userListenerStart
    case userListenerSuccess(user: UserModel?)
    case userListenerFail(error: Error)
    
    case saveLocalStart(user: UserModel?)
    case saveLocalSuccess(user: UserModel?)
    case saveLocalFail(error: Error)
    
    case signOut
    
    case deleteAccountStart
    case deleteAccountSuccess
    
    var eventName: String {
      switch self {
      case .logInStart:             return "UserManager_LogIn_Start"
      case .logInSuccess:           return "UserManager_LogIn_Success"
      
      case .userListenerStart:      return "UserManager_UserListener_Start"
      case .userListenerSuccess:    return "UserManager_UserListener_Success"
      case .userListenerFail:       return "UserManager_UserListener_Fail"
      
      case .saveLocalStart:         return "UserManager_SaveLocal_Start"
      case .saveLocalSuccess:       return "UserManager_SaveLocal_Success"
      case .saveLocalFail:          return "UserManager_SaveLocal_Fail"
      
      case .signOut:                return "UserManager_SignOut"
      
      case .deleteAccountStart:     return "UserManager_DeleteAccount_Start"
      case .deleteAccountSuccess:   return "UserManager_DeleteAccount_Success"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .logInStart(user: let user), .logInSuccess(user: let user), .userListenerSuccess(user: let user), .saveLocalStart(user: let user), .saveLocalSuccess(user: let user):
        return user?.eventParameters
      case .saveLocalFail(error: let error), .userListenerFail(error: let error):
        return error.eventParameters
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      case .saveLocalFail, .userListenerFail:
        return .severe
      default:
        return .analytic
      }
    }
  }
}
