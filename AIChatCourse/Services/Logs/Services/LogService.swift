//
//  LogService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 15/6/25.
//

import Foundation

protocol LogService {
  func identifyUser(userId: String, name: String?, email: String?)
  func addUserProperties(dict: [String: Any])
  func deleteUserProfile()
  
  func trackEvent(event: LoggableEvent)
  func trackScreenEvent(event: LoggableEvent)
}

protocol LoggableEvent {
  var eventName: String { get }
  var parameters: [String: Any]? { get }
  var type: LogType { get }
}
