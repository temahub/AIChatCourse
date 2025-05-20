//
//  Collection+EXT.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 21/5/25.
//

import Foundation

extension Collection {
  func first(upTo value: Int) -> [Element]? {
    guard !isEmpty else { return nil }
    
    let maxItems = Swift.min(count, value)
    
    return Array(prefix(maxItems))
  }
  
  func last(upTo value: Int) -> [Element]? {
    guard !isEmpty else { return nil }
    
    let maxItems = Swift.min(count, value)
    
    return Array(suffix(maxItems))
  }
}
