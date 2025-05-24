//
//  AIService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 19/5/25.
//

import SwiftUI

protocol AIService: Sendable {
  func generateImage(input: String) async throws -> UIImage
  func generateText(chats: [AIChatModel]) async throws -> AIChatModel
}
