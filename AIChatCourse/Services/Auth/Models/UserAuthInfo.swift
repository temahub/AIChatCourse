//
//  UserAuthInfo.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 13/5/25.
//

import Foundation

struct UserAuthInfo: Sendable {
  let uid: String
  let email: String?
  let isAnonymous: Bool
  let creationDate: Date?
  let lastSignInDate: Date?
  
  init(
    uid: String,
    email: String? = nil,
    isAnonymous: Bool = false,
    creationDate: Date? = nil,
    lastSignInDate: Date? = nil
  ) {
    self.uid = uid
    self.email = email
    self.isAnonymous = isAnonymous
    self.creationDate = creationDate
    self.lastSignInDate = lastSignInDate
  }
}
