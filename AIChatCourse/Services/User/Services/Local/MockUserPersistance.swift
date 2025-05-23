//
//  MockUserPersistence.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 16/5/25.
//

import Foundation

struct MockUserPersistence: LocalUserPersistence {
  let currentUSer: UserModel?
  
  init(user: UserModel? = nil) {
    self.currentUSer = user
  }
  
  func getCurrentUser() -> UserModel? {
    currentUSer
  }
  
  func saveCurrentUser(user: UserModel?) throws {
    
  }
}
