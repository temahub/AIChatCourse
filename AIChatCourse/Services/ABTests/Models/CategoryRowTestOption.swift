//
//  CategoryRowTestOption.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 14/7/25.
//

import Foundation

enum CategoryRowTestOption: String, Codable, CaseIterable {
  case original, top, hidden
  
  static var `default`: Self {
    .original
  }
}
