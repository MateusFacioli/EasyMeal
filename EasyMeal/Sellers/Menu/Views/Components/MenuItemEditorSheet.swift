//
//  MenuItemEditorSheet.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 28/12/26.
//

import PhotosUI
import SwiftUI
import UIKit

struct MenuItemEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let existingItem: MenuItem?
    let initialPendingImages: [UIImage]
    let categories: [String]
    let onSave: (MenuItem, [UIImage]) -> Void

    @State private var name: String
    @State private var descriptionText: String
    @State private var priceText: String
    @State private var selectedCategory: String
    @State private var customCategory: String = ""
    @State private var preparationTimeText: String
    @State private var ingredientsText: String
    @State private var isAvailable: Bool
    @State private var existingImageURLs: [String]
    @State private var newImages: [UIImage]
    @State private var selectedPhotoItems: [PhotosPickerItem] = []
    @State private var isLoadingPhotos = false
    @State private var validationMessage: String?
    @State private var showValidationAlert = false

    private let maxImages = 5
    private let customCategoryTag = "__custom__"

    init(
        existingItem: MenuItem? = nil,
        initialPendingImages: [UIImage] = [],
        categories: [String] = ["Lanches", "Pratos", "Bebidas", "Sobremesas", "Porções", "Outros"],
        onSave: @escaping (MenuItem, [UIImage]) -> Void
    ) {
        self.existingItem = existingItem
        self.initialPendingImages = initialPendingImages
        self.categories = categories
        self.onSave = onSave

        _name = State(initialValue: existingItem?.name ?? "")
        _descriptionText = State(initialValue: existingItem?.description ?? "")
        if let price = existingItem?.price {
            _priceText = State(initialValue: String(format: "%.2f", price).replacingOccurrences(of: ".", with: ","))
        } else {
            _priceText = State(initialValue: "")
        }

        let initialCategory = existingItem?.category ?? categories.first ?? "Lanches"
        if categories.contains(initialCategory) {
            _selectedCategory = State(initialValue: initialCategory)
        } else {
            _selectedCategory = State(initialValue: customCategoryTag)
            _customCategory = State(initialValue: initialCategory)
        }

        _preparationTimeText = State(initialValue: "\(existingItem?.preparationTime ?? 15)")
        _ingredientsText = State(initialValue: existingItem?.ingredients?.joined(separator: ", ") ?? "")
        _isAvailable = State(initialValue: existingItem?.isAvailable ?? true)
        _existingImageURLs = State(initialValue: existingItem?.imageURLs ?? [])
        _newImages = State(initialValue: initialPendingImages)
    }

    private var totalImagesCount: Int {
        existingImageURLs.count + newImages.count
    }

    private var remainingSlots: Int {
        max(0, maxImages - totalImagesCount)
    }

    var body: some View {
        NavigationStack {
            Form {
                photosSection
                detailsSection
                extrasSection
            }
            .navigationTitle(existingItem == nil ? "Novo Item" : "Editar Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(existingItem == nil ? "Adicionar" : "Salvar") {
                        saveItem()
                    }
                    .fontWeight(.semibold)
                    .disabled(isLoadingPhotos)
                }
            }
            .onChange(of: selectedPhotoItems) { newItems in
                guard !newItems.isEmpty else { return }
                loadSelectedPhotos(newItems)
            }
            .alert("Atenção", isPresented: $showValidationAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(validationMessage ?? "Verifique os campos preenchidos.")
            }
        }
    }

    // MARK: - Sections

    private var photosSection: some View {
        Section {
            if !existingImageURLs.isEmpty || !newImages.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(existingImageURLs.enumerated()), id: \.offset) { index, urlString in
                            removableImageContainer(onRemove: {
                                existingImageURLs.remove(at: index)
                            }) {
                                if let url = URL(string: urlString) {
                                    AsyncImage(url: url) { phase in
                                        switch phase {
                                        case .success(let image):
                                            image
                                                .resizable()
                                                .scaledToFill()
                                        case .failure:
                                            imagePlaceholder
                                        case .empty:
                                            ProgressView()
                                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                .background(AppColors.SystemGray.gray6)
                                        @unknown default:
                                            imagePlaceholder
                                        }
                                    }
                                } else {
                                    imagePlaceholder
                                }
                            }
                        }

                        ForEach(Array(newImages.enumerated()), id: \.offset) { index, image in
                            removableImageContainer(onRemove: {
                                newImages.remove(at: index)
                            }) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                            }
                        }
                    }
                    .padding(.vertical, 6)
                }
            }

            if remainingSlots > 0 {
                PhotosPicker(
                    selection: $selectedPhotoItems,
                    maxSelectionCount: remainingSlots,
                    matching: .images
                ) {
                    HStack {
                        Image(systemName: AppIcons.Communication.photo)
                            .foregroundColor(AppColors.Accent.primary)
                        Text(totalImagesCount == 0 ? "Adicionar imagens do produto" : "Adicionar mais imagens (\(remainingSlots) restantes)")
                            .foregroundColor(AppColors.Accent.primary)
                        Spacer()
                        if isLoadingPhotos {
                            ProgressView()
                        }
                    }
                }
                .disabled(isLoadingPhotos)
            } else {
                Text("Limite máximo de \(maxImages) imagens atingido.")
                    .font(.caption)
                    .foregroundColor(AppColors.Text.secondary)
            }
        } header: {
            Text("Imagens (\(totalImagesCount)/\(maxImages))")
        } footer: {
            Text("A primeira imagem será exibida como capa no cardápio.")
        }
    }

    private var detailsSection: some View {
        Section("Informações do Item") {
            TextField("Nome do item (ex: X-Burger Especial)", text: $name)

            VStack(alignment: .leading, spacing: 6) {
                Text("Descrição")
                    .font(.caption)
                    .foregroundColor(AppColors.Text.secondary)
                TextField(
                    "Descreva os ingredientes, tamanho, acompanhamentos...",
                    text: $descriptionText,
                    axis: .vertical
                )
                .lineLimit(2...5)
            }

            HStack {
                Text("R$")
                    .foregroundColor(AppColors.Text.secondary)
                TextField("Valor (ex: 19,90)", text: $priceText)
                    .keyboardType(.decimalPad)
            }

            Picker("Categoria", selection: $selectedCategory) {
                ForEach(categories, id: \.self) { category in
                    Text(category).tag(category)
                }
                Text("Outra categoria...").tag(customCategoryTag)
            }

            if selectedCategory == customCategoryTag {
                TextField("Digite o nome da categoria", text: $customCategory)
            }
        }
    }

    private var extrasSection: some View {
        Section("Detalhes Adicionais") {
            HStack {
                Text("Tempo de preparo (min)")
                Spacer()
                TextField("15", text: $preparationTimeText)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 70)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Ingredientes (opcional, separados por vírgula)")
                    .font(.caption)
                    .foregroundColor(AppColors.Text.secondary)
                TextField("Ex: Pão brioche, hambúrguer 180g, queijo cheddar", text: $ingredientsText)
            }

            Toggle("Disponível para pedidos", isOn: $isAvailable)
                .tint(AppColors.Accent.secondary)
        }
    }

    // MARK: - Helpers

    private func removableImageContainer<Content: View>(
        onRemove: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) -> some View {
        ZStack(alignment: .topTrailing) {
            content()
                .frame(width: 88, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            Button(action: onRemove) {
                Image(systemName: AppIcons.Navigation.close)
                    .font(.title3)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, AppColors.Accent.danger)
            }
            .offset(x: 6, y: -6)
        }
        .padding(.top, 4)
        .padding(.trailing, 4)
    }

    private var imagePlaceholder: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(AppColors.SystemGray.gray6)
            .overlay(
                Image(systemName: AppIcons.Communication.photo)
                    .foregroundColor(AppColors.Accent.disabled)
            )
    }

    private func loadSelectedPhotos(_ items: [PhotosPickerItem]) {
        isLoadingPhotos = true
        Task {
            var loaded: [UIImage] = []
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    loaded.append(image)
                }
            }

            await MainActor.run {
                let available = max(0, maxImages - existingImageURLs.count - newImages.count)
                newImages.append(contentsOf: loaded.prefix(available))
                selectedPhotoItems = []
                isLoadingPhotos = false
            }
        }
    }

    private func saveItem() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            showValidation("Informe o nome do item.")
            return
        }

        let trimmedDescription = descriptionText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDescription.isEmpty else {
            showValidation("Informe uma descrição para o item.")
            return
        }

        let normalizedPrice = priceText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "R$", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ",", with: ".")

        guard let price = Double(normalizedPrice), price > 0 else {
            showValidation("Informe um valor válido maior que zero.")
            return
        }

        let finalCategory: String
        if selectedCategory == customCategoryTag {
            let trimmedCustom = customCategory.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedCustom.isEmpty else {
                showValidation("Digite o nome da categoria personalizada.")
                return
            }
            finalCategory = trimmedCustom
        } else {
            finalCategory = selectedCategory
        }

        let parsedPrepTime = Int(preparationTimeText.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 15
        let prepTime = max(1, parsedPrepTime)

        let parsedIngredients = ingredientsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let item = MenuItem(
            id: existingItem?.id ?? UUID().uuidString,
            name: trimmedName,
            description: trimmedDescription,
            price: price,
            category: finalCategory,
            imageURLs: existingImageURLs,
            isAvailable: isAvailable,
            preparationTime: prepTime,
            ingredients: parsedIngredients.isEmpty ? nil : parsedIngredients
        )

        onSave(item, newImages)
        dismiss()
    }

    private func showValidation(_ message: String) {
        validationMessage = message
        showValidationAlert = true
    }
}
