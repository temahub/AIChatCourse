//
//  CreateAccountView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 7/5/25.
//

import SwiftUI

struct CreateAccountView: View {
  var title: String = "Create Account?"
  var subtitile: String = "Don't loose your data! Connect to SSO provider to save your account."
  
  var body: some View {
    VStack(spacing: 24) {
      VStack(alignment: .leading, spacing: 8) {
        Text(title)
          .font(.largeTitle)
          .fontWeight(.semibold)
        Text(subtitile)
          .font(.body)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      
      SignInWithAppleButtonView(
        type: .signUp,
        style: .black,
        cornerRadius: 10
      )
      .frame(height: 50)
      .anyButton(.press, action: {
        
      })
      
      Spacer()
    }
    .padding(16)
    .padding(.top, 40)
  }
}

#Preview {
  CreateAccountView()
}
