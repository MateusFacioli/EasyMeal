//
//  MenuEditorView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 28/12/26.
//

import SwiftUI
import UIKit

struct MenuEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: MenuSetupViewModel

    let isNewMenu: Bool
    @State private var draftMenu: MenuModel
    @State private var pendingImagesByItemId: [String: [UIImage]] = [:]
    @State private var itemEditorState: ItemEditorState?

    private struct ItemEditorState: Identifiable {
        let id = UUID()
        let item: MenuItem?
    }

    init(viewModel: MenuSetupViewModel, menu: MenuModel, isNewMenu: Bool) {
        self.viewModel = viewModel
        self.isNewMenu = isNewMenu
        _draftMenu = State(initialValue: menu)
    }

    var body: some View {
        ZStack {
            List {
                menuInfoSection
                itemsSection
            }
            .listStyle(.insetGrouped)
            .disabled(viewModel.isSaving)

            if viewModel.isSaving {
                savingOverlay
            }
        }
        .navigationTitle(isNewMenu ? "Novo Cardápio" : "Editar Cardápio")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Voltar") {
                    dismiss()
                }
                .disabled(viewModel.isSaving)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Salvar") {
                    saveMenu()
                }
                .fontWeight(.semibold)
                .disabled(viewModel.isSaving || draftMenu.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .sheet(item: $itemEditorState) { editorState in
            let existingItem = editorState.item
            MenuItemEditorSheet(
                existingItem: existingItem,
                initialPendingImages: existingItem.flatMap { pendingImagesByItemId[$0.id] } ?? [],
                categories: availableCategories
            ) { savedItem, newImages in
                applySavedItem(savedItem, pendingImages: newImages)
            }
        }
    }

    // MARK: - Sections

    private var menuInfoSection: some View {
        Section("Dados do Cardápio") {
            TextField("Nome (ex: Almoço Executivo, Lanches)", text: $draftMenu.name)

            TextField(
                "Descrição opcional (ex: Servido das 11h às 15h)",
                text: Binding(
                    get: { draftMenu.description ?? "" },
                    set: { draftMenu.description = $0 }
                ),
                axis: .vertical
            )
            .lineLimit(1...3)

            Toggle("Cardápio ativo (visível para clientes)", isOn: $draftMenu.isActive)
                .tint(AppColors.Accent.secondary)
        }
    }

    private var itemsSection: some View {
        Section {
            if draftMenu.items.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: AppIcons.Food.forkKnifeCircle)
                        .font(.system(size: 38))
                        .foregroundColor(AppColors.Accent.disabled)

                    Text("Nenhum item neste cardápio")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Text("Adicione produtos com fotos, descrição e preço para os clientes fazerem pedidos.")
                        .font(.caption)
                        .foregroundColor(AppColors.Text.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                ForEach(draftMenu.items.indices, id: \.self) { index in
                    let item = draftMenu.items[index]
                    MenuItemRow(
                        item: item,
                        localPreviewImage: pendingImagesByItemId[item.id]?.first,
                        isAvailable: Binding(
                            get: { draftMenu.items[index].isAvailable },
                            set: { draftMenu.items[index].isAvailable = $0 }
                        ),
                        onEdit: {
                            itemEditorState = ItemEditorState(item: item)
                        }
                    )
                }
                .onDelete(perform: deleteItems)
            }

            Button {
                itemEditorState = ItemEditorState(item: nil)
            } label: {
                Label("Adicionar Item", systemImage: AppIcons.Misc.add)
                    .font(.headline)
                    .foregroundColor(AppColors.Accent.primary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 6)
            }
        } header: {
            HStack {
                Text("Itens (\(draftMenu.items.count))")
                Spacer()
                if !draftMenu.items.isEmpty {
                    Text("Toque no item para editar")
                        .font(.caption2)
                        .foregroundColor(AppColors.Text.secondary)
                }
            }
        } footer: {
            if !pendingImagesByItemId.isEmpty {
                Text("Novas imagens selecionadas serão enviadas ao tocar em Salvar.")
            }
        }
    }

    private var savingOverlay: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                ProgressView()
                    .controlSize(.large)
                Text("Salvando cardápio...")
                    .font(.headline)
                Text("Enviando imagens e atualizando produtos")
                    .font(.caption)
                    .foregroundColor(AppColors.Text.secondary)
            }
            .padding(24)
            .background(AppColors.Background.secondary)
            .cornerRadius(16)
            .shadow(radius: 10)
        }
    }

    // MARK: - Helpers

    private var availableCategories: [String] {
        let combined = Set(viewModel.defaultCategories).union(draftMenu.displayCategories)
        return combined.sorted()
    }

    private func applySavedItem(_ savedItem: MenuItem, pendingImages: [UIImage]) {
        if let index = draftMenu.items.firstIndex(where: { $0.id == savedItem.id }) {
            draftMenu.items[index] = savedItem
        } else {
            draftMenu.items.append(savedItem)
        }

        if pendingImages.isEmpty {
            pendingImagesByItemId.removeValue(forKey: savedItem.id)
        } else {
            pendingImagesByItemId[savedItem.id] = pendingImages
        }
        draftMenu.categories = draftMenu.displayCategories
    }

    private func deleteItems(at offsets: IndexSet) {
        let removedIds = offsets.map { draftMenu.items[$0].id }
        draftMenu.items.remove(atOffsets: offsets)
        for id in removedIds {
            pendingImagesByItemId.removeValue(forKey: id)
        }
        draftMenu.categories = draftMenu.displayCategories
    }

    private func saveMenu() {
        draftMenu.categories = draftMenu.displayCategories
        viewModel.saveMenu(draftMenu, pendingImagesByItemId: pendingImagesByItemId) {
            dismiss()
        }
    }
}
