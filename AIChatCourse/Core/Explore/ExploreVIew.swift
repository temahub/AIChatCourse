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
  @State private var popularAvatars: [AvatarModel] = AvatarModel.mocks
  
  var body: some View {
    NavigationStack {
      List {
        featuredSection
        
        categorySection
        
        popularSection
      }
      .navigationTitle("Explore")
      .listStyle(.plain)
//      .listStyle(.grouped)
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
            CategoryCellView(
              title: category.rawValue.capitalized,
              imageName: Constants.randomImage
            )
            .anyButton(.press) {
              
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
        CustomListCellView(
          imageName: popularAvatars[index].profileImageName,
          title: popularAvatars[index].name,
          subtitle: popularAvatars[index].characterDescription
        )
        .anyButton(.highlight, action: {
          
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
}

#Preview {
  ExploreVIew()
}
