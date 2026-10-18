//
//  ReviewCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct ReviewCard: View {
    let review: Review
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                // Avatar
                Circle()
                    .fill(AppColors.Background.gradientBlue)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(review.userName.prefix(1))
                            .font(.headline)
                            .foregroundColor(AppColors.Accent.primary)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(review.userName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text(review.date, style: .date)
                        .font(.caption2)
                        .foregroundColor(AppColors.Accent.disabled)
                }
                
                Spacer()
                
                // Rating
                HStack(spacing: 2) {
                    ForEach(0..<5) { index in
                        Image(systemName: index < review.rating ? AppIcons.Food.star : AppIcons.Food.starIcon)
                            .font(.caption2)
                            .foregroundColor(AppColors.Accent.tertiary)
                    }
                }
            }
            
            // Review Text
            Text(review.comment)
                .font(.body)
                .lineLimit(5)
            
            // Fotos (se houver)
            if !review.imageURLs.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(review.imageURLs, id: \.self) { urlString in
                            if let url = URL(string: urlString) {
                                AsyncImage(url: url) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    AppColors.Background.gradientGray
                                }
                                .frame(width: 80, height: 80)
                                .cornerRadius(10)
                            }
                        }
                    }
                }
            }
            
            // Resposta do Comerciante (se houver)
            if let reply = review.sellerReply {
                VStack(alignment: .leading, spacing: 8) {
                    Divider()
                    
                    HStack {
                        Image(systemName: AppIcons.Misc.arrowTurnRight)
                            .font(.caption2)
                            .foregroundColor(AppColors.Accent.disabled)
                        
                        Text("Resposta do comerciante")
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.primary)
                        
                        Spacer()
                        
                        Text(reply.date, style: .date)
                            .font(.caption2)
                            .foregroundColor(AppColors.Accent.disabled)
                    }
                    
                    Text(reply.comment)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                        .padding(.leading, 20)
                }
            }
            
            // Ações
            HStack {
                Button(action: {}) {
                    HStack {
                        Image(systemName: AppIcons.Misc.thumbsUp)
                        Text("Útil")
                    }
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
                }
                
                Button(action: {}) {
                    HStack {
                        Image(systemName: AppIcons.Misc.flag)
                    }
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
                }
                .padding(.leading)
                
                Spacer()
                
                if review.helpfulCount > 0 {
                    Text("\(review.helpfulCount) pessoas acharam útil")
                        .font(.caption2)
                        .foregroundColor(AppColors.Accent.disabled)
                }
            }
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
