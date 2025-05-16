//
//  LocalUserPersistance.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 16/5/25.
//

import Foundation

protocol LocalUserPersistance {
  func getCurrentUser() -> UserModel?
  func saveCurrentUser(user: UserModel?) throws
}
