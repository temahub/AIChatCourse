//
//  ProfileModalView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 9/5/25.
//

import SwiftUI

struct ProfileModalView: View {
  var imageName: String? = Constants.randomImage
  var title: String? = "Alpha"
  var subtitle: String? = "Alien"
  var headline: String? = "An alien in the park."
  var onXMarkPressed: () -> Void = { }
  
  var body: some View {
    VStack(spacing: 0) {
      if let imageName {
        ImageLoaderView(urlString: imageName)
          .aspectRatio(1, contentMode: .fit)
          .drawingGroup() // fixed .transition(.slide) animation bug while using SDWebImageSwiftUI, KingFisher and others
      }
      
      VStack(alignment: .leading, spacing: 16) {
        if let title {
          Text(title)
            .font(.title)
            .fontWeight(.semibold)
        }
        if let subtitle {
          Text(subtitle)
            .font(.title3)
            .foregroundStyle(.secondary)
        }
        if let headline {
          Text(headline)
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
      }
      .padding(24)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(.thinMaterial)
    .clipShape(.rect(cornerRadius: 16))
    .overlay(
      Image(systemName: "xmark.circle.fill")
        .font(.title)
        .foregroundStyle(.black)
        .padding(4)
        .tappableBackground()
        .anyButton {
          onXMarkPressed()
        }
        .padding(8)
      
      , alignment: .topTrailing
    )
  }
}

#Preview("Modal w/ Image") {
  ZStack {
    Color.gray.ignoresSafeArea()
    
    ProfileModalView()
      .padding(40)
  }
}

#Preview("Modal w/out Image") {
  ZStack {
    Color.gray.ignoresSafeArea()
    
    ProfileModalView(imageName: nil)
      .padding(40)
  }
}
