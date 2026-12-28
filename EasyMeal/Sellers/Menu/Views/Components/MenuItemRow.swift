//
//  MenuItemRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
import UIKit

struct MenuItemRow: View {
    let item: MenuItem
    var localPreviewImage: UIImage? = nil
    @Binding var isAvailable: Bool
    var onEdit: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            thumbnailView
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .opacity(item.isAvailable ? 1.0 : 0.55)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)
                    .foregroundColor(item.isAvailable ? AppColors.Text.primary : AppColors.Text.secondary)
                    .lineLimit(1)

                if !item.description.isEmpty {
                    Text(item.description)
                        .font(.caption)
                        .foregroundColor(AppColors.Text.secondary)
                        .lineLimit(2)
                }

                HStack(spacing: 8) {
                    Text(item.formattedPrice)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.Accent.secondary)

                    Text(item.category)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(AppColors.SystemGray.gray6)
                        .foregroundColor(AppColors.Text.secondary)
                        .clipShape(Capsule())

                    Label("\(item.preparationTime) min", systemImage: AppIcons.Misc.timer)
                        .font(.caption2)
                        .foregroundColor(AppColors.Text.secondary)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                onEdit?()
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 4) {
                Toggle("", isOn: $isAvailable)
                    .labelsHidden()
                    .tint(AppColors.Accent.secondary)

                Text(isAvailable ? "Ativo" : "Pausado")
                    .font(.caption2)
                    .foregroundColor(isAvailable ? AppColors.Accent.secondary : AppColors.Accent.disabled)
            }
        }
        .padding(.vertical, 6)
    }

    @ViewBuilder
    private var thumbnailView: some View {
        if let localPreviewImage {
            Image(uiImage: localPreviewImage)
                .resizable()
                .scaledToFill()
        } else if let urlString = item.primaryImageURL, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    placeholderView
                case .empty:
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(AppColors.SystemGray.gray6)
                @unknown default:
                    placeholderView
                }
            }
        } else {
            placeholderView
        }
    }

    private var placeholderView: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(AppColors.SystemGray.gray6)
            .overlay(
                Image(systemName: AppIcons.Communication.photo)
                    .font(.title3)
                    .foregroundColor(AppColors.Accent.disabled)
            )
    }
}
