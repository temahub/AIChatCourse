//
//  SettingsView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 26/4/25.
//

import SwiftUI

struct SettingsView: View {
  @Environment(AppState.self) private var appState
  
  var body: some View {
    NavigationStack {
      List {
        Button {
          onSignOutPressed()
        } label: {
          Text("Sign out")
        }
      }
      .navigationTitle("Settings")
    }
  }
  
  private func onSignOutPressed() {
    // do some logic to sign user out of app!
    appState.updateViewState(showTabBarView: false)
  }
}

#Preview {
  SettingsView()
    .environment(AppState())
}
