//
//  CategoryListView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 10/5/25.
//

import SwiftUI

struct CategoryListView: View {
  @Binding var path: [NavigationPathOption]
  var category: CharacterOption = .alien
  var imageName: String = Constants.randomImage
  @State private var avatars: [AvatarModel] = AvatarModel.mocks
  
  var body: some View {
    List {
      CategoryCellView(
        title: category.plural.capitalized,
        imageName: imageName,
        font: .largeTitle,
        cornerRadius: 0
      )
      .removeListRowFormatting()
      
      ForEach(avatars) { avatar in
        CustomListCellView(
          imageName: avatar.profileImageName,
          title: avatar.name,
          subtitle: avatar.characterDescription
        )
        .anyButton(.highlight, action: {
          onAvatarPressed(avatar: avatar)
        })
        .removeListRowFormatting()
      }
    }
    .ignoresSafeArea()
    .listStyle(.plain)
  }
  
  private func onAvatarPressed(avatar: AvatarModel) {
    path.append(.chat(avatarId: avatar.id))
  }
}

#Preview {
  CategoryListView(path: .constant([]))
}
