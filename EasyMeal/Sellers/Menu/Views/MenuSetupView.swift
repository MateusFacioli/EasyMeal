//
//  MenuSetupView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import SwiftUI

struct MenuSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = MenuSetupViewModel()

    @State private var editorContext: MenuEditorContext?
    @State private var menuToDelete: MenuModel?
    @State private var showDeleteConfirmation = false

    private struct MenuEditorContext: Identifiable {
        let id = UUID()
        let menu: MenuModel
        let isNew: Bool
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.menus.isEmpty {
                    ProgressView("Carregando cardápios...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.menus.isEmpty {
                    emptyStateView
                } else {
                    menusListView
                }
            }
            .navigationTitle("Meus Cardápios")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        editorContext = MenuEditorContext(
                            menu: viewModel.makeNewMenuDraft(),
                            isNew: true
                        )
                    } label: {
                        Label("Novo Cardápio", systemImage: AppIcons.Misc.add)
                    }
                }
            }
            .onAppear {
                viewModel.loadMenus()
            }
            .sheet(item: $editorContext) { context in
                NavigationStack {
                    MenuEditorView(
                        viewModel: viewModel,
                        menu: context.menu,
                        isNewMenu: context.isNew
                    )
                }
            }
            .alert("Excluir cardápio?", isPresented: $showDeleteConfirmation, presenting: menuToDelete) { menu in
                Button("Excluir", role: .destructive) {
                    viewModel.deleteMenu(menu)
                }
                Button("Cancelar", role: .cancel) {}
            } message: { menu in
                Text("O cardápio \"\(menu.displayName)\" e seus \(menu.items.count) itens serão removidos.")
            }
            .alert("Erro", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Ocorreu um erro inesperado.")
            }
            .alert("Sucesso", isPresented: $viewModel.showSuccess) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.successMessage ?? "Cardápio salvo com sucesso!")
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: AppIcons.Business.menu)
                .font(.system(size: 56))
                .foregroundColor(AppColors.Accent.primary)

            Text("Nenhum cardápio cadastrado")
                .font(.title3)
                .fontWeight(.bold)

            Text("Crie um ou mais cardápios com fotos, descrições e preços para que os clientes façam pedidos diretamente pelo app.")
                .font(.subheadline)
                .foregroundColor(AppColors.Text.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button {
                editorContext = MenuEditorContext(
                    menu: viewModel.makeNewMenuDraft(),
                    isNew: true
                )
            } label: {
                Label("Criar Primeiro Cardápio", systemImage: AppIcons.Misc.add)
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(AppColors.Accent.primary)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.Background.primary)
    }

    private var menusListView: some View {
        List {
            Section {
                ForEach(viewModel.menus) { menu in
                    menuCardRow(menu)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editorContext = MenuEditorContext(menu: menu, isNew: false)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                menuToDelete = menu
                                showDeleteConfirmation = true
                            } label: {
                                Label("Excluir", systemImage: AppIcons.Navigation.delete)
                            }
                        }
                }
            } header: {
                Text("\(viewModel.menus.count) \(viewModel.menus.count == 1 ? "cardápio" : "cardápios")")
            } footer: {
                Text("Toque em um cardápio para editar itens, fotos e preços. Apenas cardápios ativos ficam visíveis para os clientes.")
            }

            Section {
                Button {
                    editorContext = MenuEditorContext(
                        menu: viewModel.makeNewMenuDraft(),
                        isNew: true
                    )
                } label: {
                    Label("Adicionar Novo Cardápio", systemImage: AppIcons.Misc.add)
                        .font(.headline)
                        .foregroundColor(AppColors.Accent.primary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 6)
                }
            }
        }
        .listStyle(.insetGrouped)
        .refreshable {
            viewModel.loadMenus()
        }
    }

    private func menuCardRow(_ menu: MenuModel) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(menu.isActive ? AppColors.Accent.primary.opacity(0.12) : AppColors.SystemGray.gray5)
                    .frame(width: 48, height: 48)

                Image(systemName: AppIcons.Business.menu)
                    .font(.title3)
                    .foregroundColor(menu.isActive ? AppColors.Accent.primary : AppColors.Accent.disabled)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(menu.displayName)
                        .font(.headline)
                        .lineLimit(1)

                    if !menu.isActive {
                        Text("Oculto")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(AppColors.SystemGray.gray5)
                            .foregroundColor(AppColors.Text.secondary)
                            .clipShape(Capsule())
                    }
                }

                if let description = menu.description, !description.isEmpty {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(AppColors.Text.secondary)
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    Text("\(menu.items.count) \(menu.items.count == 1 ? "item" : "itens")")
                        .font(.caption)
                        .foregroundColor(AppColors.Text.secondary)

                    if menu.items.count > 0 {
                        Text("•")
                            .foregroundColor(AppColors.Text.secondary)
                        Text("\(menu.availableItemsCount) \(menu.availableItemsCount == 1 ? "disponível" : "disponíveis")")
                            .font(.caption)
                            .foregroundColor(menu.availableItemsCount > 0 ? AppColors.Accent.secondary : AppColors.Accent.warning)
                    }
                }
            }

            Spacer(minLength: 8)

            Toggle(
                "",
                isOn: Binding(
                    get: { menu.isActive },
                    set: { viewModel.toggleMenuActive(menu, isActive: $0) }
                )
            )
            .labelsHidden()
            .tint(AppColors.Accent.secondary)
        }
        .padding(.vertical, 6)
    }
}
