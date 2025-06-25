//
//  ChatRowCellView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 4/5/25.
//

import SwiftUI

struct ChatRowCellView: View {
  var imageName: String? = Constants.randomImage
  var headline: String? = "Alpha"
  var subHeadline: String? = "This is the last message in the chat."
  var hasNewChat: Bool = true
  
  var body: some View {
    HStack(spacing: 8) {
      ZStack {
        if let imageName {
          ImageLoaderView(urlString: imageName)
        } else {
          Rectangle()
            .fill(.secondary.opacity(0.5))
        }
      }
      .frame(width: 50, height: 50)
      .clipShape(Circle())
      
      VStack(alignment: .leading, spacing: 4) {
        if let headline {
          Text(headline)
            .font(.headline)
            .lineLimit(2)
            .minimumScaleFactor(0.5)
        }
        if let subHeadline {
          Text(subHeadline)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.3)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      
      if hasNewChat {
        Text("NEW")
          .badgeButton()
          .lineLimit(1)
          .minimumScaleFactor(0.1)
          .frame(maxWidth: 50)
      }
    }
    .padding(.horizontal, 20)
    .padding(.vertical, 16)
    .background(.background)
  }
}

#Preview {
  ZStack {
    Color.gray.opacity(0.5).ignoresSafeArea()
    
    List {
      ChatRowCellView()
        .removeListRowFormatting()
      
      ChatRowCellView(hasNewChat: false)
        .removeListRowFormatting()
      
      ChatRowCellView(imageName: nil)
        .removeListRowFormatting()
      
      ChatRowCellView(headline: nil)
        .removeListRowFormatting()
      
      ChatRowCellView(subHeadline: nil)
        .removeListRowFormatting()
    }
    .listStyle(.plain)
  }
}
