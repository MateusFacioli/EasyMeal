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
            icon: AppIcons.TabBar.discover,
            leadingAction: ToolbarAction(
                icon: AppIcons.Location.currentLocation,
                title: "Localização",
                action: onLocationTap
            ),
            trailingAction: ToolbarAction(
                icon: AppIcons.Misc.filter,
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
