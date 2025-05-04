//
//  UserModel.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 4/5/25.
//

import Foundation
import SwiftUI

struct UserModel {
  let userId: String
  let dateCreated: Date?
  let didCompleteOnboarding: Bool?
  let profileColorHex: String?
  
  init(
    userId: String,
    dateCreated: Date? = nil,
    didCompleteOnboarding: Bool? = nil,
    profileColorHex: String? = nil
  ) {
    self.userId = userId
    self.dateCreated = dateCreated
    self.didCompleteOnboarding = didCompleteOnboarding
    self.profileColorHex = profileColorHex
  }
  
  var profileColorCalculated: Color {
    guard let profileColorHex else { return .accent }
    
    return Color(hex: profileColorHex)
  }
}

extension UserModel {
  static var mock: Self {
    mocks[0]
  }
  
  static var mocks: [Self] {
    [
      UserModel(
        userId: "22222222-2222-2222-2222-222222222222",
        dateCreated: Date.from(year: 2023, month: 5, day: 1, hour: 10),
        didCompleteOnboarding: true,
        profileColorHex: "#3357FF" // Cool blue
      ),
      UserModel(
        userId: "55555555-5555-5555-5555-555555555555",
        dateCreated: Date.from(year: 2023, month: 6, day: 10, hour: 14, minute: 30),
        didCompleteOnboarding: false,
        profileColorHex: "#33FF57" // Bright green
      ),
      UserModel(
        userId: "88888888-8888-8888-8888-888888888888",
        dateCreated: Date.from(year: 2023, month: 7, day: 20, hour: 9),
        didCompleteOnboarding: true,
        profileColorHex: "#FF5733" // Vibrant orange
      ),
      UserModel(
        userId: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb",
        dateCreated: Date.from(year: 2023, month: 8, day: 15, hour: 16, minute: 45),
        didCompleteOnboarding: false,
        profileColorHex: "#FF33A1" // Hot pink
      )
    ]
  }
}
