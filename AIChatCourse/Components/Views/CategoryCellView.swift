//
//  CategoryCellView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 2/5/25.
//

import SwiftUI

struct CategoryCellView: View {
  var title: String = "Aliens"
  var imageName: String = Constants.randomImage
  var font: Font = .title2
  var cornerRadius: CGFloat = 16
  
  var body: some View {
    ImageLoaderView(urlString: imageName)
      .aspectRatio(1, contentMode: .fit)
      .overlay(alignment: .bottomLeading, content: {
        Text(title)
          .font(font)
          .fontWeight(.semibold)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding()
          .foregroundStyle(.white)
          .addingGradientBackgroundForText()
          .lineLimit(1)
          .minimumScaleFactor(0.3)
      })
      .cornerRadius(cornerRadius)
  }
}

#Preview {
  VStack {
    CategoryCellView()
      .frame(width: 150)
    
    CategoryCellView()
      .frame(width: 300)
  }
}
