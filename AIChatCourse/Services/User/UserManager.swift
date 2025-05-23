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
  
  private(set) var currentUser: UserModel?
  private var userListener: Task<Void, Error>?
  
  init(services: UserServices) {
    self.remote = services.remote
    self.local = services.local
    self.currentUser = local.getCurrentUser()
    print("LOADED CURRENT USER ON LAUNCH: \(currentUser?.userId ?? "")")
    print(NSHomeDirectory())
  }
  
  func logIn(auth: UserAuthInfo, isNewUser: Bool) async throws {
    let creationVersion = isNewUser ? Utilities.appVersion : nil
    let user = UserModel(auth: auth, creationVersion: creationVersion)
    
    try await remote.saveUser(user: user)
    addCurrentUserListener(userId: auth.uid)
  }
  
  private func addCurrentUserListener(userId: String) {
    // Attach new listener
    userListener?.cancel()
    userListener = Task {
      do {
        for try await value in remote.streamUser(userId: userId) {
          self.currentUser = value
          self.saveCurrentUserLocal()
          print("User listener success: \(value.userId)")
        }
      } catch {
        print("Error attaching user listener: \(error)")
      }
    }
  }
  
  private func saveCurrentUserLocal() {
    Task {
      do {
        try local.saveCurrentUser(user: currentUser)
        print("Success save current user locally")
      } catch {
        print("Error save current user locally: \(error)")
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
