//
//  CarouselView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 1/5/25.
//

import SwiftUI

struct CarouselView<Content: View, T: Hashable & Identifiable>: View {
  let items: [T]
  @ViewBuilder var content: (T) -> Content
  @State private var selection: T?
  
  var body: some View {
    VStack(spacing: 12) {
      ScrollView(.horizontal, showsIndicators: false) {
        LazyHStack {
          ForEach(items) { item in
            content(item)
//            .padding()
            .scrollTransition(
              .interactive.threshold(.visible(0.95)),
              transition: { content, phase in
                content
                  .scaleEffect(phase.isIdentity ? 1 : 0.9)
              }
            )
            .containerRelativeFrame(.horizontal, alignment: .center)
            .id(item)
          }
        }
        .scrollTargetLayout()
      }
      .frame(height: 200)
      .scrollTargetBehavior(.viewAligned)
      .scrollPosition(id: $selection)
      .onChange(of: items.count, { _, _ in
        updateSelectionIfNeeded()
      })
      .onAppear {
        updateSelectionIfNeeded()
      }
//          .contentMargins(20, for: .scrollContent)
//          .listRowInsets(EdgeInsets())
      
      HStack(spacing: 8) {
        ForEach(items) { item in
          Circle()
            .fill(item == selection ? .accent : .secondary.opacity(0.5))
            .frame(width: 8, height: 8)
        }
      }
      .animation(.linear, value: selection)
    }
  }
  
  private func updateSelectionIfNeeded() {
    if selection == nil || selection == items.last {
      selection = items.first
    }
  }
}

#Preview {
  CarouselView(items: AvatarModel.mocks) { avatar in
    HeroCellView(
      title: avatar.name,
      subTitle: avatar.characterDescription,
      imageName: avatar.profileImageName
    )
  }
  .padding()
}
