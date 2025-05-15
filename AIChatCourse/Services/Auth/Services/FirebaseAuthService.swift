//
//  FirebaseAuthService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 13/5/25.
//

@preconcurrency import Foundation
import FirebaseAuth
import SignInAppleAsync

struct FirebaseAuthService: AuthService {
  func addAuthenticatedUserListener() -> AsyncStream<UserAuthInfo?> {
    AsyncStream { continuation in
      let listener = Auth.auth().addStateDidChangeListener { _, currentUser in
        if let currentUser {
          let user = UserAuthInfo(user: currentUser)
          continuation.yield(user)
        } else {
          continuation.yield(nil)
        }
      }
      
      continuation.onTermination = { @Sendable _ in
        Auth.auth().removeStateDidChangeListener(listener)
      }
    }
  }
  
  func getAuthenticatedUser() -> UserAuthInfo? {
    if let user = Auth.auth().currentUser {
      return UserAuthInfo(user: user)
    }
    return nil
  }
  
  func signInAnonymously() async throws -> (user: UserAuthInfo, isNewUser: Bool) {
    let result = try await Auth.auth().signInAnonymously()
    
    return result.asAuthInfo
  }
  
  /// Works with paid Apple Developer Account
  func signInApple() async throws -> (user: UserAuthInfo, isNewUser: Bool) {
    let helper = await SignInWithAppleHelper()
    let response = try await helper.signIn()
    
    let credential = OAuthProvider.credential(
      providerID: AuthProviderID.apple,
      idToken: response.token,
      rawNonce: response.nonce
    )
    
    if let user = Auth.auth().currentUser, user.isAnonymous {
      do {
        /// Try to link to existing anonymous account
        let result = try await user.link(with: credential)
        return result.asAuthInfo
      } catch let error as NSError {
        
        let authError = AuthErrorCode(rawValue: error.code)
        switch authError {
        case .providerAlreadyLinked, .credentialAlreadyInUse:
          if let secondaryCredential = error.userInfo["FIRAuthErrorUserInfoUpdatedCredentialKey"] as? AuthCredential {
            let result = try await Auth.auth().signIn(with: secondaryCredential)
            return result.asAuthInfo
          }
        default:
          break
        }
      }
    }
    
    /// Otherwise sign in to the new account
    let result = try await Auth.auth().signIn(with: credential)
    return result.asAuthInfo
  }
  
  func signOut() throws {
    try Auth.auth().signOut()
  }
  
  func deleteAccount() async throws {
    guard let user = Auth.auth().currentUser else {
      throw AuthError.userNotFound
    }
    
    try await user.delete()
  }
  
  enum AuthError: LocalizedError {
    case userNotFound
    
    var errorDescription: String? {
      switch self {
      case .userNotFound:
        return "Current authenticated user not found."
      }
    }
  }
}

extension AuthDataResult {
  var asAuthInfo: (user: UserAuthInfo, isNewUser: Bool) {
    let user = UserAuthInfo(user: user)
    let isNewUser = additionalUserInfo?.isNewUser ?? true
    
    return (user, isNewUser)
  }
}
