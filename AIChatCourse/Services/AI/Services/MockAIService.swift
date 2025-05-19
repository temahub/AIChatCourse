//
//  MockAIService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 19/5/25.
//

import SwiftUI

struct MockAIService: AIService {
  func generateImage(input: String) async throws -> UIImage {
    try await Task.sleep(for: .seconds(3))
    
    return UIImage(systemName: "star.fill")!
  }
}
