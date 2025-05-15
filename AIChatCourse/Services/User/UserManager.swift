//
//  UserManager.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 15/5/25.
//

import Foundation
import FirebaseFirestore
import SwiftfulFirestore

protocol UserService: Sendable {
  func saveUser(user: UserModel) async throws
  func markOnboardingCompleted(userId: String, profileColorHex: String) async throws
  func streamUser(userId: String) -> AsyncThrowingStream<UserModel, Error>
  func deleteUser(userId: String) async throws
}

struct FirebaseUserService: UserService {
  var collection: CollectionReference {
    Firestore.firestore().collection("users")
  }
  
  func saveUser(user: UserModel) async throws {
    try collection.document(user.userId).setData(from: user, merge: true)
//    try await collection.setDocument(document: user)
  }
  
  func markOnboardingCompleted(userId: String, profileColorHex: String) async throws {
    try await collection.document(userId).updateData([
      UserModel.CodingKeys.didCompleteOnboarding.rawValue: true,
      UserModel.CodingKeys.profileColorHex.rawValue: profileColorHex
    ])
  }
  
  func streamUser(userId: String) -> AsyncThrowingStream<UserModel, Error> {
    collection.streamDocument(id: userId)
  }
  
  func deleteUser(userId: String) async throws {
    try await collection.document(userId).delete()
//    try await collection.deleteDocument(id: userId)
  }
}

struct MockUserService: UserService {
  let currentUSer: UserModel?
  
  init(user: UserModel? = nil) {
    self.currentUSer = user
  }
  
  func saveUser(user: UserModel) async throws {
    
  }
  
  func markOnboardingCompleted(userId: String, profileColorHex: String) async throws {
    
  }
  
  func streamUser(userId: String) -> AsyncThrowingStream<UserModel, any Error> {
    AsyncThrowingStream { continuation in
      if let currentUSer {
        continuation.yield(currentUSer )
      }
    }
  }
  
  func deleteUser(userId: String) async throws {
    
  }
}

@MainActor
@Observable
class UserManager {
  private let service: UserService
  private(set) var currentUser: UserModel?
  private var userListener: Task<Void, Error>?
  
  init(service: UserService) {
    self.service = service
    self.currentUser = nil
  }
  
  func logIn(auth: UserAuthInfo, isNewUser: Bool) async throws {
    let creationVersion = isNewUser ? Utilities.appVersion : nil
    let user = UserModel(auth: auth, creationVersion: creationVersion)
    
    try await service.saveUser(user: user)
    addCurrentUserListener(userId: auth.uid)
  }
  
  private func addCurrentUserListener(userId: String) {
    // Attach new listener
    userListener?.cancel()
    userListener = Task {
      do {
        for try await value in service.streamUser(userId: userId) {
          self.currentUser = value
          print("User listener success: \(value.userId)")
        }
      } catch {
        print("Error attaching user listener: \(error)")
      }
    }
  }
  
  func markOnboardingCompleteForCurrentUser(profileColorHex: String) async throws {
    let uid = try currentUserId()
    try await service.markOnboardingCompleted(userId: uid, profileColorHex: profileColorHex)
  }
  
  func signOut() {
    userListener?.cancel()
    currentUser = nil
  }
  
  func deleteCurrentUser() async throws {
    let uid = try currentUserId()
    try await service.deleteUser(userId: uid)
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
