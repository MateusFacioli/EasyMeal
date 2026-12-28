//
//  MenuTab.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//


import SwiftUI

struct MenuTab: View {
    let seller: Seller
    @ObservedObject var viewModel: MenuTabViewModel
    @State private var selectedItem: MenuItem?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if viewModel.isLoading {
                VStack(spacing: 10) {
                    ProgressView()
                    Text("Carregando cardápios...")
                        .font(.caption)
                        .foregroundColor(AppColors.Text.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 36)
            } else if let errorMessage = viewModel.errorMessage {
                VStack(spacing: 12) {
                    Image(systemName: AppIcons.Status.warning)
                        .font(.system(size: 36))
                        .foregroundColor(AppColors.Accent.warning)
                    Text(errorMessage)
                        .font(.subheadline)
                        .foregroundColor(AppColors.Text.secondary)
                        .multilineTextAlignment(.center)
                    Button("Tentar novamente") {
                        viewModel.loadMenus(sellerId: seller.id, forceRefresh: true)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColors.Accent.primary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
            } else if viewModel.menus.isEmpty {
                emptyMenuView
            } else {
                // Seletor de múltiplos cardápios (quando o comerciante cadastrou 1 ou mais)
                if viewModel.menus.count > 1 {
                    menuSelectorSection
                } else if let singleMenu = viewModel.activeMenu {
                    singleMenuHeader(singleMenu)
                }

                // Descrição opcional do cardápio ativo
                if viewModel.menus.count > 1,
                   let description = viewModel.activeMenu?.description,
                   !description.isEmpty {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(AppColors.Text.secondary)
                        .padding(.horizontal, 4)
                }

                // Filtro de categorias
                if viewModel.categoriesForSelectedMenu.count > 1 {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(viewModel.categoriesForSelectedMenu, id: \.self) { category in
                                CategoryChip(
                                    title: category,
                                    count: viewModel.itemCount(for: category),
                                    isSelected: viewModel.selectedCategory == category
                                ) {
                                    viewModel.selectedCategory = category
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                // Lista de itens sem ScrollView aninhado (evita colapso dentro do ScrollView do SellerDetailView)
                if viewModel.filteredItems.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: AppIcons.Food.forkKnifeCircle)
                            .font(.largeTitle)
                            .foregroundColor(AppColors.Accent.disabled)
                        Text("Nenhum item nesta categoria")
                            .font(.subheadline)
                            .foregroundColor(AppColors.Text.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.filteredItems) { item in
                            MenuItemCard(
                                item: item,
                                quantity: viewModel.quantity(for: item),
                                onDecrement: {
                                    viewModel.decrementQuantity(for: item)
                                },
                                onIncrement: {
                                    viewModel.incrementQuantity(for: item)
                                },
                                onTap: {
                                    selectedItem = item
                                }
                            )
                        }
                    }
                }
            }
        }
        .onAppear {
            viewModel.loadMenus(sellerId: seller.id)
        }
        .sheet(item: $selectedItem) { item in
            MenuItemDetailView(
                item: item,
                seller: seller,
                quantity: viewModel.quantity(for: item),
                onDecrement: {
                    viewModel.decrementQuantity(for: item)
                },
                onIncrement: {
                    viewModel.incrementQuantity(for: item)
                }
            )
        }
    }

    private var menuSelectorSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cardápios (\(viewModel.menus.count))")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(AppColors.Text.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.menus) { menu in
                        let isSelected = viewModel.activeMenu?.id == menu.id
                        let selectedQty = viewModel.selectedCount(in: menu)

                        Button {
                            viewModel.selectMenu(menu)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: AppIcons.Business.menu)
                                    .font(.caption)

                                Text(menu.displayName)
                                    .font(.subheadline)
                                    .fontWeight(isSelected ? .semibold : .regular)

                                if selectedQty > 0 {
                                    Text("\(selectedQty)")
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(isSelected ? Color.white : AppColors.Brand.primaryOrange)
                                        .foregroundColor(isSelected ? AppColors.Brand.primaryOrange : .white)
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(isSelected ? AppColors.Brand.primaryOrange : AppColors.SystemGray.gray6)
                            .foregroundColor(isSelected ? .white : AppColors.Text.primary)
                            .clipShape(Capsule())
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private func singleMenuHeader(_ menu: MenuModel) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(menu.displayName)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(AppColors.Text.primary)

            if let description = menu.description, !description.isEmpty {
                Text(description)
                    .font(.caption)
                    .foregroundColor(AppColors.Text.secondary)
            }
        }
    }

    private var emptyMenuView: some View {
        VStack(spacing: 12) {
            Image(systemName: AppIcons.Business.menu)
                .font(.system(size: 46))
                .foregroundColor(AppColors.Accent.disabled)

            Text("Cardápio não disponível")
                .font(.headline)
                .foregroundColor(AppColors.Text.secondary)

            Text("Este comerciante ainda não cadastrou cardápios ativos.")
                .font(.caption)
                .foregroundColor(AppColors.Text.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
    }
}
