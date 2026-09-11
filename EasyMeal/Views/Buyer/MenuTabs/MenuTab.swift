//
//  MenuTab.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//


import SwiftUI

struct MenuTab: View {
    let seller: Seller
    @StateObject private var viewModel = MenuTabViewModel()
    @State private var selectedCategory: String = "Todos"
    @State private var selectedItem: MenuItem?
    @State private var showItemDetail = false
    
    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading {
                ProgressView("Carregando cardápio...") 
                    .frame(maxWidth: .infinity, minHeight: 200)
            } else if viewModel.menuItems.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: AppIcons.Business.menuIcon)
                        .font(.system(size: 50))
                        .foregroundColor(AppColors.Accent.disabled)
                    
                    Text("Cardápio não disponível")
                        .font(.headline)
                        .foregroundColor(AppColors.Accent.disabled)
                    
                    Text("Este comerciante ainda não cadastrou seu cardápio")
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, minHeight: 200)
                .padding()
            } else {
                // Categorias
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        CategoryChip(
                            title: "Todos",
                            count: viewModel.menuItems.count,
                            isSelected: selectedCategory == "Todos",
                            action: { selectedCategory = "Todos" }
                        )
                        
                        ForEach(viewModel.categories, id: \.self) { category in
                            let count = viewModel.menuItems.filter { $0.category == category }.count
                            CategoryChip(
                                title: category,
                                count: count,
                                isSelected: selectedCategory == category,
                                action: { selectedCategory = category }
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }
                
                // Itens do Cardápio
                ScrollView {
                    LazyVStack(spacing: 12) {
                        let filteredItems = selectedCategory == "Todos" 
                            ? viewModel.menuItems 
                            : viewModel.menuItems.filter { $0.category == selectedCategory }
                        
                        ForEach(filteredItems) { item in
                            MenuItemCard(item: item)
                                .onTapGesture {
                                    selectedItem = item
                                    showItemDetail = true
                                }
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $showItemDetail) {
            if let item = selectedItem {
                MenuItemDetailView(item: item, seller: seller)
            }
        }
        .onAppear {
            viewModel.loadMenu(sellerId: seller.id)
        }
    }
}
