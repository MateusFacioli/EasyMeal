//
//  SearchBar.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 04/06/26.
//

import SwiftUI

struct SearchBar: View {
    @Binding var searchText: String

    var body: some View {
        HStack {
            Image(systemName: AppIcons.TabBar.discover)
                .foregroundColor(AppColors.Accent.disabled)

            TextField("Buscar comércios...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())

            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: AppIcons.Navigation.close)
                        .foregroundColor(AppColors.Accent.disabled)
                }
            }
        }
        .padding(12)
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
