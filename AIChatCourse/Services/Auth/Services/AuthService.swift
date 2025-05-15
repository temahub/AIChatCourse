//
//  AuthService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 15/5/25.
//

import SwiftUI

protocol AuthService: Sendable {
  func addAuthenticatedUserListener(onListenerAttached: (any NSObjectProtocol) -> Void) -> AsyncStream<UserAuthInfo?>
  func getAuthenticatedUser() -> UserAuthInfo?
  func signInAnonymously() async throws -> (user: UserAuthInfo, isNewUser: Bool)
  /// Works with paid Apple Developer Account
  func signInApple() async throws -> (user: UserAuthInfo, isNewUser: Bool)
  func signOut() throws
  func deleteAccount() async throws
}
