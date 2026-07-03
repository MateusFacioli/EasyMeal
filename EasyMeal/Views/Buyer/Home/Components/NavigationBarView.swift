//
//  NavigationBarView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 04/06/26.
//

import SwiftUI

struct NavigationBarView: View {
    let onLocationTap: () -> Void
    let onFilterTap: () -> Void

    var body: some View {
        HStack {
            Button(action: onLocationTap) {
                Image(systemName: "location.fill")
                    .foregroundColor(.white)
                    .font(.system(size: 20))
            }

            Spacer()

            Text("EasyMeal")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.white)

            Spacer()

            Button(action: onFilterTap) {
                Image(systemName: "slider.horizontal.3")
                    .foregroundColor(.white)
                    .font(.system(size: 20))
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(AppColors.Accent.info)
    }
}
