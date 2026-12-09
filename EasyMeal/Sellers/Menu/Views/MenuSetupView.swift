//
//  MenuSetupView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import SwiftUI

struct MenuSetupView: View {
    @StateObject private var viewModel = MenuSetupViewModel()
    @Environment(\.presentationMode) private var presentationMode
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Produtos")) {
                    ForEach(viewModel.menuItems) { item in
                        MenuItemRow(item: item)
                    }
                    .onDelete(perform: viewModel.deleteMenuItem)
                }
                MenuItemFormSection(viewModel: viewModel)
            }
            .navigationBarTitle("Cardápio", displayMode: .inline)
            .navigationBarItems(
                leading: Button("Cancelar") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Salvar") {
                    viewModel.saveMenu()
                }
            )
            .onAppear {
                viewModel.loadMenu()
            }
        }
    }
}
