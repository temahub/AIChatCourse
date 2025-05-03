//
//  ImageLoaderView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 27/4/25.
//

import SwiftUI
import SDWebImageSwiftUI

struct ImageLoaderView: View {
  var urlString: String = Constants.randomImage
  var resizingMode: ContentMode = .fill
  
  var body: some View {
    Rectangle()
      .opacity(0.001)
      .overlay {
        WebImage(url: URL(string: urlString))
          .resizable()
          .indicator(.activity)
          .aspectRatio(contentMode: resizingMode)
          .allowsHitTesting(false)
      }
      .clipped()
  }
}

#Preview {
  ImageLoaderView()
    .frame(width: 400, height: 500)
}
