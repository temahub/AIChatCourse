//
//  LocalUserPersistence.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 16/5/25.
//

import Foundation

protocol LocalUserPersistence {
  func getCurrentUser() -> UserModel?
  func saveCurrentUser(user: UserModel?) throws
}
