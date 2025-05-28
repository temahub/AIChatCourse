//
//  MockChatService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 29/5/25.
//

import Foundation

struct MockChatService: ChatService {
  func createNewChat(chat: ChatModel) async throws {
    
  }
  
  func getChat(userId: String, avatarId: String) async throws -> ChatModel? {
    ChatModel.mock
  }
  
  func getAllChats(userId: String) async throws -> [ChatModel] {
    ChatModel.mocks
  }
  
  func addChatMessage(chatId: String, message: ChatMessageModel) async throws {
    
  }
  
  func getLastChatMessage(chatId: String) async throws -> ChatMessageModel? {
    ChatMessageModel.mocks.randomElement()
  }
  
  func streamChatMessages(chatId: String) -> AsyncThrowingStream<[ChatMessageModel], Error> {
    AsyncThrowingStream { _ in
      
    }
  }
  
  func deleteChat(chatId: String) async throws {
    
  }
  func deleteAllChatsForUser(userId: String) async throws {
    
  }
  
  func reportChat(report: ChatReportModel) async throws {
    
  }
}
