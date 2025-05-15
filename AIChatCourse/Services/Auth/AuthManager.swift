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
  private(set) var auth: UserAuthInfo?
  private var taskListener: Task<Void, Error>?
  
  init(service: AuthService) {
    self.service = service
    self.auth = service.getAuthenticatedUser()
    self.addAuthListener()
  }
  
  private func addAuthListener() {
    // Attach new listener
    taskListener?.cancel()
    taskListener = Task {
      for await value in service.addAuthenticatedUserListener() {
        self.auth = value
        print("Auth listener success: \(value?.uid ?? "no uid")")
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
    try service.signOut()
    auth = nil
  }
  
  func deleteAccount() async throws {
    try await service.deleteAccount()
    auth = nil
  }
  
  enum AuthError: LocalizedError {
    case notSignedIn
  }
}
