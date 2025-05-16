//
//  FileManagerUserPersistance.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 16/5/25.
//

import Foundation

struct FileManagerUserPersistance: LocalUserPersistance {
  private let userDocumetnKey = "current_user"
  
  func getCurrentUser() -> UserModel? {
    try? FileManager.getDocument(key: userDocumetnKey)
  }
  
  func saveCurrentUser(user: UserModel?) throws {
    try FileManager.saveDocument(key: userDocumetnKey, value: user)
  }
}
