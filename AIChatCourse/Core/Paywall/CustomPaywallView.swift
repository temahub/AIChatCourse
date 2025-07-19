//
//  CustomPaywallView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 19/7/25.
//

import SwiftUI

struct CustomPaywallView: View {
  
  var products: [AnyProduct] = []
  var title: String = "Try Premium Today!"
  var subtitle: String = "Try unlimited access and exclusive features for premium members."
  
  var onBackButtonPressed: () -> Void = { }
  var onRestorePurchasePressed: () -> Void = { }
  var onPurchaseProductPressed: (AnyProduct) -> Void = { _ in }
  
  var body: some View {
    ZStack {
      Color.blue.ignoresSafeArea()
      
      VStack(spacing: 0) {
        Spacer(minLength: 0)
        
        VStack(spacing: 24) {
          Text(title)
            .font(.largeTitle)
            .fontWeight(.semibold)
          
          Text(subtitle)
            .font(.subheadline)
        }
        .foregroundStyle(.white)
        .padding(40)
        
        VStack(spacing: 8) {
          ForEach(products) { product in
            productRow(product: product)
          }
          
          Text("Already have a subscription?\nRestore purchase")
            .font(.callout)
            .fontWeight(.medium)
            .underline()
            .foregroundStyle(.white)
            .anyButton(.plain) {
              onRestorePurchasePressed()
            }
            .padding(16)
        }
        Spacer(minLength: 0)
        Spacer(minLength: 0)
      }
    }
    .multilineTextAlignment(.center)
    .overlay(
      Image(systemName: "xmark.circle.fill")
        .foregroundStyle(.white)
        .font(.title)
        .padding(8)
        .tappableBackground()
        .anyButton(.plain, action: {
          onBackButtonPressed()
        })
        .padding(16)
      
      , alignment: .topLeading
    )
  }
  
  private func productRow(product: AnyProduct) -> some View {
    VStack(alignment: .leading) {
      HStack(spacing: 0) {
        VStack(alignment: .leading, spacing: 4) {
          Text(product.title)
            .font(.headline)
          Text(product.priceString)
            .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        
        Text("START")
          .badgeButton()
      }
      Divider()
      Text(product.subtitle)
        .font(.body)
        .foregroundStyle(.secondary)
    }
    .padding(16)
    .background(.background)
    .cornerRadius(16)
    .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 2)
    .anyButton(.press, action: {
      onPurchaseProductPressed(product)
    })
    .padding(16)
  }
}

#Preview {
  CustomPaywallView(
    products: AnyProduct.mocks
  )
}
