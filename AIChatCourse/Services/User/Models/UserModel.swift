//
//  UserModel.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 4/5/25.
//

import Foundation
import SwiftUI
// import IdentifiableByString

// struct UserModel: Codable, StringIdentifiable {
struct UserModel: Codable {
//  var id: String {
//    userId
//  }
  
  let userId: String
  let email: String?
  let isAnonymous: Bool?
  let creationDate: Date?
  let creationVersion: String?
  let lastSignIn: Date?
  let didCompleteOnboarding: Bool?
  let profileColorHex: String?
  
  init(
    userId: String,
    email: String? = nil,
    isAnonymous: Bool? = nil,
    creationDate: Date? = nil,
    creationVersion: String? = nil,
    lastSignIn: Date? = nil,
    didCompleteOnboarding: Bool? = nil,
    profileColorHex: String? = nil
  ) {
    self.userId = userId
    self.email = email
    self.isAnonymous = isAnonymous
    self.creationDate = creationDate
    self.creationVersion = creationVersion
    self.lastSignIn = lastSignIn
    self.didCompleteOnboarding = didCompleteOnboarding
    self.profileColorHex = profileColorHex
  }
  
  init(auth: UserAuthInfo, creationVersion: String?) {
    self.init(
      userId: auth.uid,
      email: auth.email,
      isAnonymous: auth.isAnonymous,
      creationDate: auth.creationDate,
      creationVersion: creationVersion,
      lastSignIn: auth.lastSignInDate
    )
  }
  
  enum CodingKeys: String, CodingKey {
    case userId = "user_id"
    case email
    case isAnonymous = "is_anonymous"
    case creationDate = "creation_date"
    case creationVersion = "creation_version"
    case lastSignIn = "last_sign_in_date"
    case didCompleteOnboarding = "did_complete_onboarding"
    case profileColorHex = "profile_color_hex"
  }
  
  var eventParameters: [String: Any] {
    let dict: [String: Any?] = [
      "user_\(CodingKeys.userId.rawValue)": userId,
      "user_\(CodingKeys.email.rawValue)": email,
      "user_\(CodingKeys.isAnonymous.rawValue)": isAnonymous,
      "user_\(CodingKeys.creationDate.rawValue)": creationDate,
      "user_\(CodingKeys.creationVersion.rawValue)": creationVersion,
      "user_\(CodingKeys.lastSignIn.rawValue)": lastSignIn,
      "user_\(CodingKeys.didCompleteOnboarding.rawValue)": didCompleteOnboarding,
      "user_\(CodingKeys.profileColorHex.rawValue)": profileColorHex
    ]
    
    return dict.compactMapValues({ $0 })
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
        userId: UserAuthInfo.mock().uid,
        creationDate: Date.from(year: 2023, month: 5, day: 1, hour: 10),
        didCompleteOnboarding: true,
        profileColorHex: "#3357FF" // Cool blue
      ),
      UserModel(
        userId: "55555555-5555-5555-5555-555555555555",
        creationDate: Date.from(year: 2023, month: 6, day: 10, hour: 14, minute: 30),
        didCompleteOnboarding: false,
        profileColorHex: "#33FF57" // Bright green
      ),
      UserModel(
        userId: "88888888-8888-8888-8888-888888888888",
        creationDate: Date.from(year: 2023, month: 7, day: 20, hour: 9),
        didCompleteOnboarding: true,
        profileColorHex: "#FF5733" // Vibrant orange
      ),
      UserModel(
        userId: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb",
        creationDate: Date.from(year: 2023, month: 8, day: 15, hour: 16, minute: 45),
        didCompleteOnboarding: false,
        profileColorHex: "#FF33A1" // Hot pink
      )
    ]
  }
}
