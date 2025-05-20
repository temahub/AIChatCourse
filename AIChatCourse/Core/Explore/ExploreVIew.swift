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
  
  @State private var path: [NavigationPathOption] = []
  
  var body: some View {
    NavigationStack(path: $path) {
      List {
        if featuredAvatars.isEmpty && popularAvatars.isEmpty {
          ProgressView()
            .padding(40)
            .frame(maxWidth: .infinity)
            .removeListRowFormatting()
        }
        
        if !featuredAvatars.isEmpty {
          featuredSection
        }
        if !popularAvatars.isEmpty {
          categorySection
          popularSection
        }
      }
      .navigationTitle("Explore")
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
            if let imageName = popularAvatars.first(where: { $0.characterOption == category })?.profileImageName {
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
  
  private func onAvatarPressed(avatar: AvatarModel) {
    path.append(.chat(avatarId: avatar.id))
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
  }
  
  private func loadPopularAvatars() async {
    // if already loaded, no need to fetch again
    guard popularAvatars.isEmpty else { return }
    
    do {
      popularAvatars = try await avatarManager.getPopularAvatars()
    } catch {
      print("Error loading popular avatars: \(error)")
    }
  }
}

#Preview {
  ExploreVIew()
    .environment(AvatarManager(service: MockAvatarService()))
}
