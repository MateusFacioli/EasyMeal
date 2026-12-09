//
//  MenuItemRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct MenuItemRow: View {
    let item: MenuItem

    var body: some View {
        HStack {
            if let imageUrl = item.imageURLs.first, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    AppColors.Accent.disabled
                }
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                AppColors.Accent.disabled
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            VStack(alignment: .leading) {
                Text(item.name).fontWeight(.medium)
                Text(item.formattedPrice)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.secondary)
                Text(item.category)
                    .font(.caption2)
                    .foregroundColor(AppColors.Accent.disabled)
            }

            Spacer()

            Toggle("", isOn: Binding(
                get: { item.isAvailable },
                set: { _ in }
            ))
            .labelsHidden()
        }
    }
}
