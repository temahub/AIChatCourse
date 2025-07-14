//
//  LocalABTestService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 14/7/25.
//

import Foundation

@MainActor
class LocalABTestService: ABTestService {
  @UserDefault(key: ActiveABTests.CodingKeys.createAccountTest.rawValue, startingValue: .random())
  private var createAccountTest: Bool
  @UserDefault(key: ActiveABTests.CodingKeys.onboardingCommunityTest.rawValue, startingValue: .random())
  private var onboardingCommunityTest: Bool
  @UserDefaultEnum(key: ActiveABTests.CodingKeys.categoryRowTest.rawValue, startingValue: CategoryRowTestOption.allCases.randomElement()!)
  private var categoryRowTest: CategoryRowTestOption
  
  var activeTests: ActiveABTests {
    ActiveABTests(
      createAccountTest: createAccountTest,
      onboardingCommunityTest: onboardingCommunityTest,
      categoryRowTest: categoryRowTest
    )
  }
  
  init() {
    print(NSHomeDirectory())
  }
  
  func saveUpdatedConfig(updatedTests: ActiveABTests) throws {
    createAccountTest = updatedTests.createAccountTest
    onboardingCommunityTest = updatedTests.onboardingCommunityTest
    categoryRowTest = updatedTests.categoryRowTest
  }
  
  func fetchUpdatedConfig() async throws -> ActiveABTests {
    activeTests
  }
}
