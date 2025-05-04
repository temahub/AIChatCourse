//
//  ButtonViewModifiers.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 3/5/25.
//

import SwiftUI

struct HighlightButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .overlay {
        configuration.isPressed ? Color.accent.opacity(0.4) : Color.accent.opacity(0)
      }
      .animation(.smooth, value: configuration.isPressed)
  }
}

struct PressableButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 0.95 : 1)
      .animation(.smooth, value: configuration.isPressed)
  }
}

enum ButtonStyleOption {
  case press, highlight, plain
}

extension View {
  
  @ViewBuilder
  func anyButton(_ option: ButtonStyleOption = .plain, action: @escaping () -> Void) -> some View {
    switch option {
    case .press:
      self.pressableButton(action: action)
    case .highlight:
      self.highlightButton(action: action)
    case .plain:
      self.plainButton(action: action)
    }
  }
  
  private func plainButton(action: @escaping () -> Void) -> some View {
    Button {
      action()
    } label: {
      self
    }
    .buttonStyle(PlainButtonStyle())
  }
  
  private func highlightButton(action: @escaping () -> Void) -> some View {
    Button {
      action()
    } label: {
      self
    }
    .buttonStyle(HighlightButtonStyle())
  }
  
  private func pressableButton(action: @escaping () -> Void) -> some View {
    Button {
      action()
    } label: {
      self
    }
    .buttonStyle(PressableButtonStyle())
  }
}

#Preview {
  VStack {
    Button {
      // action
    } label: {
      Text("Hello, World!")
        .padding()
        .frame(maxWidth: .infinity)
        .tappableBackground()
    }
    .buttonStyle(HighlightButtonStyle())
    .padding()
    
    Text("Hello, World!")
      .padding()
      .frame(maxWidth: .infinity)
      .tappableBackground()
      .anyButton(.highlight) {
        
      }
    
    Text("Hello, World!")
      .frame(maxWidth: .infinity)
      .callToActionButton()
      .padding()
      .tappableBackground()
      .anyButton(.press) {
        
      }
    
    Text("Hello, World!")
      .frame(maxWidth: .infinity)
      .callToActionButton()
      .padding()
      .tappableBackground()
      .anyButton(.plain) {
        
      }
  }
}
