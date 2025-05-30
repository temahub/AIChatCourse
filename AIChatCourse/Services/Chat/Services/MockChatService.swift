//
//  MockChatService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 29/5/25.
//

import Foundation

@MainActor
class MockChatService: ChatService {
  let chat: [ChatModel]
  @Published var messages: [ChatMessageModel]
  let delay: Double
  let showError: Bool
  private var taskListener: Task<Void, Error>?
  
  init(
    chat: [ChatModel] = ChatModel.mocks,
    messages: [ChatMessageModel] = ChatMessageModel.mocks,
    delay: Double = 0.0,
    showError: Bool = false
  ) {
    self.chat = chat
    self.messages = messages
    self.delay = delay
    self.showError = showError
  }
  
  deinit {
    taskListener?.cancel()
  }
  
  func createNewChat(chat: ChatModel) async throws {
    
  }
  
  func getChat(userId: String, avatarId: String) async throws -> ChatModel? {
    ChatModel.mock
  }
  
  func getAllChats(userId: String) async throws -> [ChatModel] {
    ChatModel.mocks
  }
  
  func markChatMessageAsSeen(chatId: String, messageId: String, userId: String) async throws {
    
  }
  
  func addChatMessage(chatId: String, message: ChatMessageModel) async throws {
    messages.append(message)
  }
  
  func getLastChatMessage(chatId: String) async throws -> ChatMessageModel? {
    ChatMessageModel.mocks.randomElement()
  }
  
  func streamChatMessages(chatId: String) -> AsyncThrowingStream<[ChatMessageModel], Error> {
    AsyncThrowingStream { continuation in
      continuation.yield(messages)
      
      taskListener?.cancel()
      taskListener = Task {
        for await _ in $messages.values {
          continuation.yield(messages)
        }
      }
    }
  }
  
  func deleteChat(chatId: String) async throws {
    
  }
  func deleteAllChatsForUser(userId: String) async throws {
    
  }
  
  func reportChat(report: ChatReportModel) async throws {
    
  }
}
