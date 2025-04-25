//
//  ProfileView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct ProfileView: View {
  @State private var showSettingView: Bool = false
  
  var body: some View {
    NavigationStack {
      Text("Profile")
        .navigationTitle("Profile")
        .toolbar {
          ToolbarItem(placement: .topBarTrailing) {
            settingsButton
          }
        }
    }
    .sheet(isPresented: $showSettingView) {
      Text("Settings View")
    }
  }
  
  private var settingsButton: some View {
    Button {
      onSettingsButtonPressed()
    } label: {
      Image(systemName: "gear")
        .font(.headline)
    }
  }
  
  private func onSettingsButtonPressed() {
    showSettingView = true
  }
}

#Preview {
  ProfileView()
}
