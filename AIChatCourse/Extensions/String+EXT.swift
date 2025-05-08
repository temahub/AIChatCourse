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
}
