//
//  TabBarView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct TabBarView: View {
  var body: some View {
      TabView {
        ExploreVIew()
        .tabItem {
          Label("Explore", systemImage: "eyes")
        }
        
        ChatsView()
        .tabItem {
          Label("Chats", systemImage: "bubble.left.and.bubble.right.fill")
        }
        
        ProfileView()
        .tabItem {
          Label("Profile", systemImage: "person.fill")
        }
      }
  }
}

#Preview {
  TabBarView()
}
