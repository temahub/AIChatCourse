//
//  RemoteUserService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 16/5/25.
//

import Foundation

protocol RemoteUserService: Sendable {
  func saveUser(user: UserModel) async throws
  func markOnboardingCompleted(userId: String, profileColorHex: String) async throws
  func streamUser(userId: String) -> AsyncThrowingStream<UserModel, Error>
  func deleteUser(userId: String) async throws
}
