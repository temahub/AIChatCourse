//
//  ModalSupportView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 9/5/25.
//

import SwiftUI

struct ModalSupportView<Content: View>: View {
  @Binding var showModal: Bool
  @ViewBuilder var content: Content
  
  var body: some View {
    ZStack {
      if showModal {
        Color.black.opacity(0.4)
          .ignoresSafeArea()
          .transition(AnyTransition.opacity.animation(.smooth))
          .onTapGesture {
            showModal = false
          }
          .zIndex(1)
        
        content
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .ignoresSafeArea()
          .zIndex(2)
      }
    }
    .zIndex(3)
    .animation(.bouncy, value: showModal)
  }
}

extension View {
  func showModal(
    showModal: Binding<Bool>,
    @ViewBuilder content: () -> some View
  ) -> some View {
    self
      .overlay {
        ModalSupportView(showModal: showModal) {
          content()
        }
      }
  }
}

#Preview {
  @Previewable @State var showModal: Bool = false
  
  Button("Click me") {
    showModal = true
  }
  .frame(maxWidth: .infinity, maxHeight: .infinity)
  .showModal(showModal: $showModal) {
    RoundedRectangle(cornerRadius: 30)
      .padding(40)
      .aspectRatio(1, contentMode: .fit)
      .onTapGesture {
        showModal = false
      }
      .transition(.move(edge: .top))
  }
}
