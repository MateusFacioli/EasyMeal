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
        PageToolbarView(
            title: "Home",
            subtitle: "Encontre comércios perto de você",
            icon: "magnifyingglass",
            leadingAction: ToolbarAction(
                icon: "location.fill",
                title: "Localização",
                action: onLocationTap
            ),
            trailingAction: ToolbarAction(
                icon: "slider.horizontal.3",
                title: "Filtros",
                action: onFilterTap
            ),
            userType: .buyer
        )
    }
}

#Preview {
    NavigationBarView(
        onLocationTap: { print("Localização") },
        onFilterTap: { print("Filtros") }
    )
}
