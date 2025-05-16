//
//  MockUserService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 16/5/25.
//

import Foundation

struct MockUserService: RemoteUserService {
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
