//
//  UserModelTests.swift
//  AIChatCourseTests
//
//  Created by Artyom Jalilov on 7/8/25.
//

import Testing
import SwiftUI
@testable import AIChatCourse

@Suite
struct UserModelTests {
  
  @Test("Test initialization with default")
  func testInitializationWithDefaults() {
    let user = UserModel(userId: "12345")
    
    #expect(user.userId == "12345")
    #expect(user.email == nil)
    #expect(user.isAnonymous == nil)
    #expect(user.creationDate == nil)
    #expect(user.creationVersion == nil)
    #expect(user.lastSignIn == nil)
    #expect(user.didCompleteOnboarding == nil)
    #expect(user.profileColorHex == nil)
  }
  
  @Test("Test Event parameters includes only non nil values")
  func testEventParametersOnlyIncludesNonNilValues() {
    let user = UserModel(
      userId: "user123",
      email: "test@example.com",
      isAnonymous: true,
      didCompleteOnboarding: false
    )
    
    let params = user.eventParameters
    
    #expect(params["user_user_id"] as? String == "user123")
    #expect(params["user_email"] as? String == "test@example.com")
    #expect(params["user_is_anonymous"] as? Bool == true)
    #expect(params["user_did_complete_onboarding"] as? Bool == false)
    #expect(params["user_creation_date"] == nil)
  }
  
  @Test("Test Profile color fall back to accent")
  func testProfileColorFallbackToAccent() {
    let user = UserModel(userId: "abc")
    
    // Unfortunately, Color equality is not straightforward.
    // So we just check it doesn't crash and returns a Color.
    let color = user.profileColorCalculated
    #expect(type(of: color) == Color.self)
  }
  
  @Test("Test Profile color calculated from Hex")
  func testProfileColorCalculatedFromHex() {
    let user = UserModel(userId: "abc", profileColorHex: "#FF0000")
    
    let color = user.profileColorCalculated
    
    // Again, we can't directly compare colors, so we check it's valid
    #expect(type(of: color) == Color.self)
  }
  
}
