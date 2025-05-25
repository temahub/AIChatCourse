//
//  UserServices.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 16/5/25.
//

import Foundation

protocol UserServices {
  var remote: RemoteUserService { get }
  var local: LocalUserPersistence { get }
}

struct MockUserServices: UserServices {
  internal let remote: RemoteUserService
  internal let local: LocalUserPersistence
  
  init(user: UserModel? = UserModel.mock) {
    self.remote = MockUserService(user: user)
    self.local = MockUserPersistence(user: user)
  }
}

struct ProductionUserServices: UserServices {
  internal let remote: RemoteUserService = FirebaseUserService()
  internal let local: LocalUserPersistence = FileManagerUserPersistence()
}
