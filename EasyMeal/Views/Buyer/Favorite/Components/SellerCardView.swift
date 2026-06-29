//
//  SellerCardView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 22/06/26.
//

import SwiftUI
import Combine

struct SellerCardView: View {
    let seller: Seller
    
    var body: some View {
        HStack(spacing: 15) {
            // Imagem do vendedor
            if let imageURL = seller.profileImageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { image in
                    image.resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "storefront.fill")
                        .font(.title)
                        .foregroundColor(.blue)
                }
                .frame(width: 60, height: 60)
                .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "storefront.fill")
                            .foregroundColor(.blue)
                    )
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(seller.businessName)
                    .font(.headline)
                Text(seller.safeDescription)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                HStack(spacing: 5) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundColor(.yellow)
                    Text(seller.formattedRating)
                        .font(.caption)
                        .fontWeight(.medium)
                    
                    Text("•")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text(seller.isOnline ? "Online" : "Offline")
                        .font(.caption)
                        .foregroundColor(seller.isOnline ? .green : .gray)
                }
            }
            
            Spacer()
            
            Image(systemName: "heart.fill")
                .foregroundColor(.red)
                .font(.title3)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
