//
//  MockAIService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 19/5/25.
//

import SwiftUI

struct MockAIService: AIService {
  let delay: Double
  let showError: Bool
  
  init(delay: Double = 0.5, showError: Bool = false) {
    self.delay = delay
    self.showError = showError
  }
  
  private func tryShowError() throws {
    if showError {
      throw URLError(.unknown)
    }
  }
  
  func generateImage(input: String) async throws -> UIImage {
    try await Task.sleep(for: .seconds(delay))
    try tryShowError()
    return UIImage(systemName: "star.fill")!
  }
  
  func generateText(chats: [AIChatModel]) async throws -> AIChatModel {
    try await Task.sleep(for: .seconds(delay))
    try tryShowError()
    return AIChatModel(role: .assistant, message: "This is returned Mock text from AI.")
  }
}
