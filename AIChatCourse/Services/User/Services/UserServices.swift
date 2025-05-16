//
//  UserServices.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 16/5/25.
//

import Foundation

protocol UserServices {
  var remote: RemoteUserService { get }
  var local: LocalUserPersistance { get }
}

struct MockUserServices: UserServices {
  internal let remote: RemoteUserService
  internal let local: LocalUserPersistance
  
  init(user: UserModel? = nil) {
    self.remote = MockUserService(user: user)
    self.local = MockUserPersistance(user: user)
  }
}

struct ProductionUserServices: UserServices {
  internal let remote: RemoteUserService = FirebaseUserService()
  internal let local: LocalUserPersistance = FileManagerUserPersistance()
}
