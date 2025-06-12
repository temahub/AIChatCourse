//
//  ExploreVIew.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct ExploreVIew: View {
  @Environment(AvatarManager.self) private var avatarManager
  
  @State private var categories: [CharacterOption] = CharacterOption.allCases
  
  @State private var featuredAvatars: [AvatarModel] = []
  @State private var popularAvatars: [AvatarModel] = []
  @State private var isLoadingFeatured: Bool = true
  @State private var isLoadingPopular: Bool = true
  
  @State private var path: [NavigationPathOption] = []
  @State private var showDevSettings: Bool = false
  
  private var showDevSettingsButton: Bool {
    #if DEV || MOCK
    return true
    #else
    return false
    #endif
  }
  
  var body: some View {
    NavigationStack(path: $path) {
      List {
        if featuredAvatars.isEmpty && popularAvatars.isEmpty {
          ZStack {
            if isLoadingFeatured || isLoadingPopular {
              loadingIndicator
            } else {
              errorMessageView
            }
          }
          .removeListRowFormatting()
          .listRowSeparator(.hidden)
        }
        
        if !featuredAvatars.isEmpty {
          featuredSection
        }
        if !popularAvatars.isEmpty {
          categorySection
          popularSection
        }
      }
      .buttonStyle(BorderlessButtonStyle())
      .navigationTitle("Explore")
      .toolbar(content: {
        ToolbarItem(placement: .topBarLeading) {
          if showDevSettingsButton {
            devSettingsButton
          }
        }
      })
      .sheet(isPresented: $showDevSettings, content: {
        DevSettingsView()
      })
      .listStyle(.plain)
      .navigationDestinationForCoreModul(path: $path)
      .task {
        await loadFeaturedAvatars()
      }
      .task {
        await loadPopularAvatars()
      }
    }
  }
  
  private var devSettingsButton: some View {
    Text("DEV 🤫")
      .badgeButton()
      .anyButton(.press) {
        onDevSettingsPressed()
      }
  }
  
  private func onDevSettingsPressed() {
    showDevSettings = true
  }
  
  private var loadingIndicator: some View {
    ProgressView()
      .padding(40)
      .frame(maxWidth: .infinity)
      .removeListRowFormatting()
      .listRowSeparator(.hidden)
  }
  
  private var errorMessageView: some View {
    VStack(alignment: .center, spacing: 8) {
      Text("Error")
        .font(.headline)
      Text("Please check your internet connection and try again.")
        .font(.subheadline)
        .foregroundStyle(.secondary)
      Button("Try again") {
        onTryAgainPressed()
      }
      .foregroundStyle(.background)
      .padding(10)
      .background(.blue.gradient)
      .clipShape(Capsule())
      .zIndex(5)
    }
    .frame(maxWidth: .infinity)
    .multilineTextAlignment(.center)
    .padding(40)
  }
  
  private var featuredSection: some View {
    Section {
      CarouselView(items: featuredAvatars) { avatar in
        HeroCellView(
          title: avatar.name,
          subTitle: avatar.characterDescription,
          imageName: avatar.profileImageName
        )
        .anyButton(.press) {
          onAvatarPressed(avatar: avatar)
        }
      }
      .wrapForListStability()
      .removeListRowFormatting()
    } header: {
      Text("Featured")
        .font(.title2)
        .fontWeight(.bold)
    }
    .listRowSeparator(.hidden)
  }
  
  private var categorySection: some View {
    Section {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 12) {
          ForEach(categories, id: \.self) { category in
            if let imageName = popularAvatars.last(where: { $0.characterOption == category })?.profileImageName {
              CategoryCellView(
                title: category.plural.capitalized,
                imageName: imageName
              )
              .anyButton(.press) {
                onCategoryPressed(category: category, imageName: imageName)
              }
            }
          }
        }
        .scrollTargetLayout()
      }
      .frame(height: 140)
      .scrollTargetBehavior(.viewAligned)
      .wrapForListStability()
      .removeListRowFormatting()
    } header: {
      Text("Categories")
        .font(.title2)
        .fontWeight(.bold)
    }
    .listRowSeparator(.hidden)
  }
  
  private var popularSection: some View {
    Section {
      ForEach(popularAvatars.indices, id: \.self) { index in
        let avatar = popularAvatars[index]
        CustomListCellView(
          imageName: avatar.profileImageName,
          title: avatar.name,
          subtitle: avatar.characterDescription
        )
        .anyButton(.highlight, action: {
          onAvatarPressed(avatar: avatar)
        })
        .removeListRowFormatting()
        // Hide the top divider for the first row.
        .listRowSeparator(index == 0 ? .hidden : .automatic, edges: .top)
        // Hide the bottom divider for the last row.
        .listRowSeparator(index == popularAvatars.count - 1 ? .hidden : .automatic, edges: .bottom)
      }
    } header: {
      Text("Popular")
        .font(.title2)
        .fontWeight(.bold)
    }
  }
  
  private func onTryAgainPressed() {
    isLoadingFeatured = true
    isLoadingPopular = true
    Task {
      await loadFeaturedAvatars()
    }
    Task {
      await loadPopularAvatars()
    }
  }
  
  private func onAvatarPressed(avatar: AvatarModel) {
    path.append(.chat(avatarId: avatar.id, chat: nil))
  }
  
  private func onCategoryPressed(category: CharacterOption, imageName: String) {
    path.append(.category(category: category, imageName: imageName))
  }
  
  private func loadFeaturedAvatars() async {
    // if already loaded, no need to fetch again
    guard featuredAvatars.isEmpty else { return }
    
    do {
      featuredAvatars = try await avatarManager.getFeaturedAvatars()
    } catch {
      print("Error loading featured avatars: \(error)")
    }
    
    isLoadingFeatured = false
  }
  
  private func loadPopularAvatars() async {
    // if already loaded, no need to fetch again
    guard popularAvatars.isEmpty else { return }
    
    do {
      popularAvatars = try await avatarManager.getPopularAvatars()
    } catch {
      print("Error loading popular avatars: \(error)")
    }
    
    isLoadingPopular = false
  }
}

#Preview("Has data") {
  ExploreVIew()
    .environment(AvatarManager(remote: MockAvatarService()))
    .previewEnvironment()
}

#Preview("No data") {
  ExploreVIew()
    .environment(AvatarManager(remote: MockAvatarService(avatars: [], delay: 2.0)))
    .previewEnvironment()
}

#Preview("Slow loading") {
  ExploreVIew()
    .environment(AvatarManager(remote: MockAvatarService(delay: 10)))
    .previewEnvironment()
}
