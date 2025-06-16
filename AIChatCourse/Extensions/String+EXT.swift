//
//  String+EXT.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 8/5/25.
//

import Foundation

extension String {
  func containsAny(of substrings: [String]) -> Bool {
    substrings.contains(where: { self.lowercased().contains($0.lowercased()) })
  }
  
  func clipped(maxCharacters: Int) -> String {
    String(prefix(maxCharacters))
  }
  
  func replaceSpacesWithUnderscores() -> String {
    self.replacingOccurrences(of: " ", with: "_")
  }
  
  static func convertToString(_ value: Any) -> String? {
    switch value {
    case let value as String:
      return value
    case let value as Int:
      return String(value)
    case let value as Double:
      return String(value)
    case let value as Float:
      return String(value)
    case let value as Bool:
      return String(value)
    case let value as Date:
      return value.formatted(date: .abbreviated, time: .shortened)
    case let array as [Any]:
      return array.compactMap({ String.convertToString($0) }).sorted().joined(separator: ", ")
    case let value as CustomStringConvertible:
      return value.description
    default:
      return nil
    }
  }
}
