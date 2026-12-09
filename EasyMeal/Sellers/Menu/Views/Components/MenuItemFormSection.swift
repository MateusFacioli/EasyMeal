//
//  MenuItemFormSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI
import PhotosUI

struct MenuItemFormSection: View {
    @ObservedObject var viewModel: MenuSetupViewModel

    var body: some View {
        Section(header: Text("Adicionar Produto")) {
            TextField("Nome do Produto", text: $viewModel.newItemName)
            TextField("Descrição", text: $viewModel.newItemDescription)
            TextField("Preço", text: $viewModel.newItemPrice)
                .keyboardType(.decimalPad)

            Picker("Categoria", selection: $viewModel.selectedCategory) {
                ForEach(viewModel.categories, id: \.self) { category in
                    Text(category).tag(category)
                }
            }

            TextField("Tempo de Preparo (minutos)", text: $viewModel.newItemPrepTime)
                .keyboardType(.numberPad)

            PhotosPicker(
                selection: $viewModel.selectedPhotos,
                maxSelectionCount: 5,
                matching: .images
            ) {
                Label("Adicionar Fotos", systemImage: AppIcons.Communication.photoIcon)
            }

            if !viewModel.loadedImages.isEmpty {
                ScrollView(.horizontal) {
                    HStack {
                        ForEach(0..<viewModel.loadedImages.count, id: \.self) { index in
                            Image(uiImage: viewModel.loadedImages[index])
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 80, height: 80)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }

            Button(action: viewModel.addMenuItem) {
                HStack {
                    Image(systemName: AppIcons.Misc.add)
                    Text("Adicionar Produto")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.canAddMenuItem)
        }
    }
}
