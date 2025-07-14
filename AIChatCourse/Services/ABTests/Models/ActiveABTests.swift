//
//  ActiveABTests.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 14/7/25.
//

import Foundation
import FirebaseRemoteConfig

struct ActiveABTests: Codable {
  private(set) var createAccountTest: Bool
  private(set) var onboardingCommunityTest: Bool
  private(set) var categoryRowTest: CategoryRowTestOption
  
  init(createAccountTest: Bool, onboardingCommunityTest: Bool, categoryRowTest: CategoryRowTestOption) {
    self.createAccountTest = createAccountTest
    self.onboardingCommunityTest = onboardingCommunityTest
    self.categoryRowTest = categoryRowTest
  }
  
  enum CodingKeys: String, CodingKey {
    case createAccountTest = "_202507_CreateAccTest"
    case onboardingCommunityTest = "_202507_OnbCommunityAccTest"
    case categoryRowTest = "_202507_CategoryRowTest"
  }
  
  var eventParameters: [String: Any] {
    let dict: [String: Any?] = [
      "test\(CodingKeys.createAccountTest.rawValue)": createAccountTest,
      "test\(CodingKeys.onboardingCommunityTest.rawValue)": onboardingCommunityTest,
      "test\(CodingKeys.categoryRowTest.rawValue)": categoryRowTest.rawValue
    ]
    
    return dict.compactMapValues({ $0 })
  }
  
  mutating func update(createAccountTest newValue: Bool) {
    createAccountTest = newValue
  }
  
  mutating func update(onboardingCommunityTest newValue: Bool) {
    onboardingCommunityTest = newValue
  }
  
  mutating func update(categoryRowTest newValue: CategoryRowTestOption) {
    categoryRowTest = newValue
  }
}

/// Remote config from Firebase
extension ActiveABTests {
  init(config: RemoteConfig) {
    let createAccountTest = config.configValue(forKey: ActiveABTests.CodingKeys.createAccountTest.rawValue).boolValue
    print("FOUND CREATE ACCOUNT DATA: \(createAccountTest)")
    self.createAccountTest = createAccountTest
    
    let onboardingCommunityTest = config.configValue(forKey: ActiveABTests.CodingKeys.onboardingCommunityTest.rawValue).boolValue
    self.onboardingCommunityTest = onboardingCommunityTest
    
    let categoryRowTest = config.configValue(forKey: ActiveABTests.CodingKeys.categoryRowTest.rawValue).stringValue
    if let option = CategoryRowTestOption(rawValue: categoryRowTest) {
      self.categoryRowTest = option
    } else {
      self.categoryRowTest = .default
    }
  }
  
  // Converted to NSObject dictionary to setDefaults within FirebaseABTestService
  var asNSObjectDictionary: [String: NSObject]? {
    [
      CodingKeys.createAccountTest.rawValue: createAccountTest as NSObject,
      CodingKeys.onboardingCommunityTest.rawValue: onboardingCommunityTest as NSObject,
      CodingKeys.categoryRowTest.rawValue: categoryRowTest.rawValue as NSObject
    ]
  }
}
