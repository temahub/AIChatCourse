//
//  ChatBubbleView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 8/5/25.
//

import SwiftUI

struct ChatBubbleView: View {
  var text: String = "This is sample text."
  var textColor: Color = .primary
  var backgroundColor: Color = Color(uiColor: .systemGray6)
  var showImage: Bool = true
  var imageName: String?
  var onImgaePressed: (() -> Void)?
  
  let offset: CGFloat = 14
  
  var body: some View {
    HStack(alignment: .top, spacing: 8) {
      if showImage {
        ZStack {
          if let imageName {
            ImageLoaderView(urlString: imageName)
              .anyButton {
                onImgaePressed?()
              }
          } else {
            Rectangle()
              .fill(.secondary)
          }
        }
        .frame(width: 45, height: 45)
        .clipShape(Circle())
        .offset(y: offset)
      }
      
      Text(text)
        .font(.body)
        .foregroundStyle(textColor)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(backgroundColor)
        .cornerRadius(6)
    }
    .padding(.bottom, showImage ? offset : 0)
  }
}

#Preview {
  ScrollView {
    VStack(spacing: 16) {
      ChatBubbleView()
      ChatBubbleView(text: "This is the sample text. This is the sample text. This is the sample text. This is the sample text. This is the sample text.")
      
      ChatBubbleView(
        textColor: .white,
        backgroundColor: .accent,
        showImage: false,
        imageName: nil
      )
      ChatBubbleView(
        text: "This is the sample text. This is the sample text. This is the sample text. This is the sample text. This is the sample text.",
        textColor: .white,
        backgroundColor: .accent,
        showImage: false,
        imageName: nil
      )
    }
    .background(.blue)
    .padding(8)
    
    VStack(spacing: 16) {
        ChatBubbleView()
        ChatBubbleView(text: "This is a chat bubble with a lot of text that wraps to multiple lines and it keeps on going. This is a chat bubble with a lot of text that wraps to multiple lines and it keeps on going.")

        ChatBubbleView(
            textColor: .white,
            backgroundColor: .accent,
            showImage: false,
            imageName: nil
        )
        
        ChatBubbleView(
            text: "This is a chat bubble with a lot of text that wraps to multiple lines and it keeps on going. This is a chat bubble with a lot of text that wraps to multiple lines and it keeps on going.",
            textColor: .white,
            backgroundColor: .accent,
            showImage: false,
            imageName: nil
        )
    }
    .padding(8)
  }
}
