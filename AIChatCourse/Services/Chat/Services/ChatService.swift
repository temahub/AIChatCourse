//
//  ChatService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 29/5/25.
//

import Foundation

protocol ChatService: Sendable {
  func createNewChat(chat: ChatModel) async throws
  func getChat(userId: String, avatarId: String) async throws -> ChatModel?
  func getAllChats(userId: String) async throws -> [ChatModel]
  func markChatMessageAsSeen(chatId: String, messageId: String, userId: String) async throws
  func addChatMessage(chatId: String, message: ChatMessageModel) async throws
  func getLastChatMessage(chatId: String) async throws -> ChatMessageModel?
  @MainActor func streamChatMessages(chatId: String) -> AsyncThrowingStream<[ChatMessageModel], Error>
  func deleteChat(chatId: String) async throws
  func deleteAllChatsForUser(userId: String) async throws
  func reportChat(report: ChatReportModel) async throws
}
