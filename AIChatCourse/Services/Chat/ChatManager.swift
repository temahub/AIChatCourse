//
//  ChatManager.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/5/25.
//

import Foundation

protocol ChatService: Sendable {
  func createNewChat(chat: ChatModel) async throws
  func getChat(userId: String, avatarId: String) async throws -> ChatModel?
  func getAllChats(userId: String) async throws -> [ChatModel]
  func addChatMessage(chatId: String, message: ChatMessageModel) async throws
  func getLastChatMessage(chatId: String) async throws -> ChatMessageModel?
  func streamChatMessages(chatId: String) -> AsyncThrowingStream<[ChatMessageModel], Error>
}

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
}

import FirebaseFirestore
import SwiftfulFirestore

struct FirebaseChatService: ChatService {
  private var collection: CollectionReference {
    Firestore.firestore().collection("chats")
  }
  
  private func messagesCollection(chatId: String) -> CollectionReference {
    collection.document(chatId).collection("messages")
  }
  
  func createNewChat(chat: ChatModel) async throws {
    try collection.document(chat.id).setData(from: chat, merge: true)
  }
  
  func getChat(userId: String, avatarId: String) async throws -> ChatModel? {
//    let result: [ChatModel] = try await collection
//      .whereField(ChatModel.CodingKeys.userID.rawValue, isEqualTo: userId)
//      .whereField(ChatModel.CodingKeys.avatarID.rawValue, isEqualTo: avatarId)
//      .getAllDocuments()
//    
//    return result.first
    
    try await collection.getDocument(id: ChatModel.chatId(userId: userId, avatarId: avatarId))
  }
  
  func getAllChats(userId: String) async throws -> [ChatModel] {
    try await collection
      .whereField(ChatModel.CodingKeys.userID.rawValue, isEqualTo: userId)
      .getAllDocuments()
  }
  
  func addChatMessage(chatId: String, message: ChatMessageModel) async throws {
    // Add the message to chat sub-collection
    try messagesCollection(chatId: chatId).document(message.id).setData(from: message, merge: true)
    
    // Update chat dateModified
    try await collection.document(chatId).updateData([
      ChatModel.CodingKeys.dateModified.rawValue: Date.now
    ])
  }
  
  func getLastChatMessage(chatId: String) async throws -> ChatMessageModel? {
    let messages: [ChatMessageModel] = try await messagesCollection(chatId: chatId)
      .order(by: ChatMessageModel.CodingKeys.dateCreated.rawValue, descending: true)
      .limit(to: 1)
      .getAllDocuments()
    
    return messages.first
  }
  
  func streamChatMessages(chatId: String) -> AsyncThrowingStream<[ChatMessageModel], Error> {
    messagesCollection(chatId: chatId).streamAllDocuments()
  }
}

@MainActor
@Observable
class ChatManager {
  private let service: ChatService
  
  init(service: ChatService) {
    self.service = service
  }
  
  func createNewChat(chat: ChatModel) async throws {
    try await service.createNewChat(chat: chat)
  }
  
  func getChat(userId: String, avatarId: String) async throws -> ChatModel? {
    try await service.getChat(userId: userId, avatarId: avatarId)
  }
  
  func getAllChats(userId: String) async throws -> [ChatModel] {
    try await service.getAllChats(userId: userId)
  }
  
  func addChatMessage(chatId: String, message: ChatMessageModel) async throws {
    try await service.addChatMessage(chatId: chatId, message: message)
  }
  
  func getLastChatMessage(chatId: String) async throws -> ChatMessageModel? {
    try await service.getLastChatMessage(chatId: chatId)
  }
  
  func streamChatMessages(chatId: String) -> AsyncThrowingStream<[ChatMessageModel], Error> {
    service.streamChatMessages(chatId: chatId)
  }
}
