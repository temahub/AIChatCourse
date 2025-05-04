//
//  Date+EXT.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 4/5/25.
//

import Foundation

extension Date {
  static func from(year: Int, month: Int, day: Int, hour: Int = 0, minute: Int = 0, second: Int = 0) -> Date {
    let calendar = Calendar(identifier: .gregorian)
    var components = DateComponents()
    
    components.year = year
    components.month = month
    components.day = day
    components.hour = hour
    components.minute = minute
    components.second = second
    
    return calendar.date(from: components) ?? Date()
  }
}
