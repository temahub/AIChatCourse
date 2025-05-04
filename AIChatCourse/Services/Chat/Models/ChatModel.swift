//
//  ChatModel.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 4/5/25.
//

import Foundation

struct ChatModel: Identifiable {
  let id: UUID
  let userID: UUID
  let avatarID: UUID
  let dateCreated: Date
  let dateModified: Date
  
  init(
    id: UUID = UUID(),
    userID: UUID,
    avatarID: UUID,
    dateCreated: Date,
    dateModified: Date
  ) {
    self.id = id
    self.userID = userID
    self.avatarID = avatarID
    self.dateCreated = dateCreated
    self.dateModified = dateModified
  }
}

extension ChatModel {
  static var mock: ChatModel {
    mocks[0]
  }
  
  static var mocks: [ChatModel] {
    [
      ChatModel(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
        userID: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
        avatarID: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
        dateCreated: Date.from(year: 2023, month: 5, day: 1, hour: 10),
        dateModified: Date.from(year: 2023, month: 5, day: 2, hour: 14)
      ),
      ChatModel(
        id: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
        userID: UUID(uuidString: "55555555-5555-5555-5555-555555555555")!,
        avatarID: UUID(uuidString: "66666666-6666-6666-6666-666666666666")!,
        dateCreated: Date.from(year: 2023, month: 6, day: 10, hour: 8, minute: 30),
        dateModified: Date.from(year: 2023, month: 6, day: 10, hour: 15, minute: 45)
      ),
      ChatModel(
        id: UUID(uuidString: "77777777-7777-7777-7777-777777777777")!,
        userID: UUID(uuidString: "88888888-8888-8888-8888-888888888888")!,
        avatarID: UUID(uuidString: "99999999-9999-9999-9999-999999999999")!,
        dateCreated: Date.from(year: 2023, month: 7, day: 15, hour: 9),
        dateModified: Date.from(year: 2023, month: 7, day: 16, hour: 18)
      ),
      ChatModel(
        id: UUID(uuidString: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")!,
        userID: UUID(uuidString: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb")!,
        avatarID: UUID(uuidString: "cccccccc-cccc-cccc-cccc-cccccccccccc")!,
        dateCreated: Date.from(year: 2023, month: 8, day: 20),
        dateModified: Date.from(year: 2023, month: 8, day: 21, hour: 12)
      )
    ]
  }
}
