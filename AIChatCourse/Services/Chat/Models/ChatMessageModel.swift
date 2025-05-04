//
//  ChatMessageModel.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 4/5/25.
//

import Foundation

struct ChatMessageModel: Identifiable {
  let id: UUID
  let chatID: UUID
  let authorID: UUID?
  let content: String?
  let seenByIds: [UUID]?
  let dateCreated: Date?
  
  init(
    id: UUID = UUID(),
    chatID: UUID,
    authorID: UUID? = nil,
    content: String? = nil,
    seenByIds: [UUID]? = nil,
    dateCreated: Date? = nil
  ) {
    self.id = id
    self.chatID = chatID
    self.authorID = authorID
    self.content = content
    self.seenByIds = seenByIds
    self.dateCreated = dateCreated
  }
  
  func  hasBeenSeenBy(userID: UUID) -> Bool {
    guard let seenByIds else { return false }
    
    return seenByIds.contains(userID)
  }
}

extension ChatMessageModel {
  static var mock: ChatMessageModel {
    mocks[0]
  }
  
  static var mocks: [ChatMessageModel] {
    [
      ChatMessageModel(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
        chatID: UUID(uuidString: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")!,
        authorID: UUID(uuidString: "22222222-2222-2222-2222-222222222222"),
        content: "Hello! How are you?",
        seenByIds: [UUID(uuidString: "33333333-3333-3333-3333-333333333333")!],
        dateCreated: Date.from(year: 2023, month: 5, day: 1, hour: 10, minute: 15)
      ),
      ChatMessageModel(
        id: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
        chatID: UUID(uuidString: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb")!,
        authorID: UUID(uuidString: "55555555-5555-5555-5555-555555555555"),
        content: "Let's meet at 2 PM.",
        seenByIds: [UUID(uuidString: "66666666-6666-6666-6666-666666666666")!, UUID(uuidString: "77777777-7777-7777-7777-777777777777")!],
        dateCreated: Date.from(year: 2023, month: 6, day: 10, hour: 8, minute: 45)
      ),
      ChatMessageModel(
        id: UUID(uuidString: "88888888-8888-8888-8888-888888888888")!,
        chatID: UUID(uuidString: "cccccccc-cccc-cccc-cccc-cccccccccccc")!,
        authorID: UUID(uuidString: "99999999-9999-9999-9999-999999999999"),
        content: "Check out this link: https://example.com",
        seenByIds: [UUID(uuidString: "00000000-0000-0000-0000-000000000000")!],
        dateCreated: Date.from(year: 2023, month: 7, day: 15, hour: 11, minute: 30)
      ),
      ChatMessageModel(
        id: UUID(uuidString: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")!,
        chatID: UUID(uuidString: "dddddddd-dddd-dddd-dddd-dddddddddddd")!,
        authorID: UUID(uuidString: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb"),
        content: "Great to see you all here!",
        seenByIds: nil, // No one has seen the message yet
        dateCreated: Date.from(year: 2023, month: 8, day: 20, hour: 14)
      )
    ]
  }
}
