//
//  ExploreVIew.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct ExploreVIew: View {
  @State private var featuredAvatars: [AvatarModel] = AvatarModel.mocks
  @State private var categories: [CharacterOption] = CharacterOption.allCases
  
  var body: some View {
    NavigationStack {
      List {
        featuredSection
        
        categorySection
      }
      .navigationTitle("Explore")
      .listStyle(.plain)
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
      }
      .wrapForListStability()
      .removeListRowFormatting()
    } header: {
      Text("Featured Avatars")
        .padding(.horizontal)
    }
    .listRowSeparator(.hidden)
  }
  
  private var categorySection: some View {
    Section {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 12) {
          ForEach(categories, id: \.self) { category in
            CategoryCellView(
              title: category.rawValue.capitalized,
              imageName: Constants.randomImage
            )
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
        .padding(.horizontal)
    }
    .listRowSeparator(.hidden)
  }
}

#Preview {
  ExploreVIew()
}
