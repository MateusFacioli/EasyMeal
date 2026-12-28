//
//  SellerDetailView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//
import SwiftUI
import MapKit

struct SellerDetailView: View {
    @StateObject private var viewModel: SellerDetailViewModel
    @StateObject private var menuViewModel = MenuTabViewModel()
    @Environment(\.dismiss) var dismiss
    
    init(seller: Seller, buyerCoordinate: CLLocationCoordinate2D?) {
        _viewModel = StateObject(wrappedValue: SellerDetailViewModel(
            seller: seller,
            buyerCoordinate: buyerCoordinate
        ))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            contentView
        }
        .background(AppColors.Background.primary)
        .safeAreaInset(edge: .bottom) {
            if menuViewModel.totalItemsCount > 0 {
                orderSummaryBar
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: menuViewModel.totalItemsCount)
        .onAppear { viewModel.loadData() }
        .onDisappear { viewModel.cleanup() }
        .sheet(isPresented: $menuViewModel.showOrderConfirmationSheet) {
            OrderConfirmationSheet(
                viewModel: menuViewModel,
                seller: viewModel.currentSeller
            )
        }
        .alert(viewModel.availabilityAlertTitle, isPresented: $viewModel.showAvailabilityAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.availabilityAlertMessage)
        }
        .alert("Pedido Realizado!", isPresented: $menuViewModel.showOrderSuccessAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            if let order = menuViewModel.lastCreatedOrder {
                Text("Pedido #\(order.id.prefix(8)) enviado para \(viewModel.currentSeller.businessName) no valor de \(order.formattedTotal).")
            } else {
                Text("Seu pedido foi salvo com sucesso!")
            }
        }
        .alert("Erro no Pedido", isPresented: $menuViewModel.showOrderErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(menuViewModel.orderErrorMessage ?? "Não foi possível salvar seu pedido.")
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            VStack(alignment: .center, spacing: 2) {
                Text("Detalhes do comerciante")
                    .font(.title)
                    .fontWeight(.bold)
            }
            Spacer()

            if viewModel.isLoadingSeller {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityLabel("Atualizando dados do comerciante")
            }

            Button("Fechar") {
                dismiss()
            }
        }
        .padding()
        .background(AppColors.Background.primary)
    }
    
    // MARK: - Loading
    private var loadingView: some View {
        VStack(spacing: 20) {
            Spacer()
            ProgressView().scaleEffect(1.5)
            Text("Carregando informações...")
                .font(.headline)
                .foregroundColor(AppColors.Accent.disabled)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Content
    private var contentView: some View {
        ScrollView {
            VStack(spacing: 20) {
                sellerInfoView
                menuSectionView
                mapSectionView
                Spacer(minLength: 30)
            }
        }
    }
    
    // MARK: - Seller Info
    private var sellerInfoView: some View {
        VStack(spacing: 12) {
            sellerProfileImageView
            HStack(spacing: 12) {
                Text(viewModel.currentSeller.businessName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(viewModel.currentSeller.isOnline ? "🟢 Online" : "🔴 Offline")
                    .font(.caption)
                    .foregroundColor(viewModel.currentSeller.isOnline ? AppColors.Accent.secondary : AppColors.Accent.danger)
            }
            
            if viewModel.currentSeller.safeRating > 0 {
                ratingView
            }
            
            if !viewModel.currentSeller.safeDescription.isEmpty {
                Text(viewModel.currentSeller.safeDescription)
                    .font(.body)
                    .foregroundColor(AppColors.Accent.disabled)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            if let distance = viewModel.currentSeller.distance {
                Label(viewModel.formatDistance(distance), systemImage: AppIcons.Location.currentLocation)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.disabled)
            }
        }
        .padding(.top, 8)
    }
    
    private var sellerProfileImageView: some View {
        Group {
            if let profileImageURL = viewModel.currentSeller.profileImageURL,
               let url = URL(string: profileImageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 110, height: 110)
                .clipShape(Circle())
            } else {
                Image(systemName: AppIcons.Business.storeCircle)
                    .font(.system(size: 70))
                    .foregroundColor(AppColors.Accent.primary)
                    .frame(width: 110, height: 110)
                    .background(AppColors.Background.gradientBlue)
                    .clipShape(Circle())
            }
        }
        .accessibilityLabel("Foto do comerciante")
    }

    private var menuSectionView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Cardápio")
                    .font(.headline)
                Spacer()
                if menuViewModel.totalItemsCount > 0 {
                    Text("\(menuViewModel.totalItemsCount) \(menuViewModel.totalItemsCount == 1 ? "item selecionado" : "itens selecionados")")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.Brand.primaryOrange)
                }
            }
            .padding(.horizontal)

            MenuTab(seller: viewModel.currentSeller, viewModel: menuViewModel)
                .padding(.horizontal)
        }
        .padding(.top, 8)
    }

    private var orderSummaryBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(menuViewModel.totalItemsCount) \(menuViewModel.totalItemsCount == 1 ? "item" : "itens") no pedido")
                    .font(.caption)
                    .foregroundColor(AppColors.Text.secondary)
                Text(menuViewModel.formattedOrderTotal)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.Text.primary)
            }

            Spacer()

            Button {
                menuViewModel.showOrderConfirmationSheet = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: AppIcons.TabBar.orders)
                    Text("Finalizar Pedido")
                        .fontWeight(.semibold)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(AppColors.Brand.primaryOrange)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(AppColors.Background.secondary)
        .shadow(color: AppColors.Shadow.medium, radius: 8, x: 0, y: -2)
    }

    private var ratingView: some View {
        HStack(spacing: 4) {
            Image(systemName: AppIcons.Food.star)
                .foregroundColor(AppColors.Accent.warning)
                .font(.caption)
            Text(String(format: "%.1f", viewModel.currentSeller.safeRating))
                .font(.subheadline)
                .fontWeight(.semibold)
            Text("(\(viewModel.currentSeller.safeTotalReviews))")
                .font(.caption)
                .foregroundColor(AppColors.Accent.disabled)
        }
    }
    
    // MARK: - Map Section
    private var mapSectionView: some View {
        VStack(alignment: .leading, spacing: 12) {
            routeHeaderView
            
            RouteMapViewRepresentable(
                region: $viewModel.region,
                annotations: viewModel.annotations,
                route: viewModel.route,
                transportMode: viewModel.selectedTransportMode
            )
            .frame(height: 250)
            .cornerRadius(10)
            .padding(.horizontal)
            
            if viewModel.isLoadingRoute {
                routeLoadingView
            }
            
            if viewModel.showRoute, let time = viewModel.travelTime, let dist = viewModel.travelDistance {
                routeInfoView(time: time, dist: dist)
            }
        }
        .padding(.top, 8)
    }
    
    private var routeHeaderView: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("📍 Localização")
                    .font(.headline)

                Spacer()

                if viewModel.currentBuyerCoordinate != nil, !viewModel.showRoute {
                    Button(action: { viewModel.toggleRoute() }) {
                        Label("Traçar rota", systemImage: AppIcons.Location.route)
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(AppColors.Background.gradientBlue)
                            .foregroundColor(AppColors.Accent.primary)
                            .cornerRadius(10)
                    }
                }
            }

            if viewModel.showRoute {
                RouteModePickerView(
                    selectedMode: viewModel.selectedTransportMode,
                    isLoading: viewModel.isLoadingRoute,
                    onSelect: viewModel.selectTransportMode
                )

                Button("Ocultar rota", systemImage: AppIcons.Navigation.close) {
                    viewModel.toggleRoute()
                }
                .font(.caption)
                .foregroundColor(AppColors.Accent.disabled)
            }
        }
        .padding(.horizontal)
    }
    
    private var routeLoadingView: some View {
        HStack {
            Spacer()
            ProgressView("Calculando rota...")
                .font(.caption)
            Spacer()
        }
    }
    
    private func routeInfoView(time: String, dist: String) -> some View {
        VStack(spacing: 12) {
            if viewModel.liveBuyerCoordinate != nil {
                liveIndicatorView
            }

            HStack(spacing: 16) {
                RouteInfoItem(
                    icon: AppIcons.Location.distance,
                    value: dist,
                    label: "Distância",
                    color: AppColors.Accent.primary
                )
                Divider()
                    .frame(height: 40)
                RouteInfoItem(
                    icon: viewModel.selectedTransportMode.icon,
                    value: time,
                    label: viewModel.selectedTransportMode.title,
                    color: viewModel.isWalkingRoute
                        ? AppColors.Accent.secondary
                        : AppColors.Accent.tertiary
                )
            }
            .padding()
            .background(AppColors.Background.gradientGray)
            .cornerRadius(10)

            if viewModel.isWalkingRoute {
                WalkingSafetyBannerView()
            }

            stepsToggleButton

            if viewModel.showSteps {
                stepsListView
            }
        }
        .padding(.horizontal)
    }
    
    private var liveIndicatorView: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(AppColors.Accent.secondary)
                .frame(width: 6, height: 6)
                .blinkingEffect()
            Text("Ao vivo")
                .font(.caption2)
                .foregroundColor(AppColors.Accent.secondary)
        }
    }
    
    private var stepsToggleButton: some View {
        Button(action: { viewModel.showSteps.toggle() }) {
            HStack {
                Image(systemName: viewModel.showSteps ? AppIcons.Misc.chevronUp : AppIcons.Misc.listBullet)
                Text(viewModel.showSteps ? "Ocultar passos" : "Ver passo a passo")
            }
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(AppColors.Accent.primary)
        }
    }
    
    private var stepsListView: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(viewModel.routeSteps, id: \.index) { item in
                StepRowView(
                    index: item.index,
                    total: item.total,
                    step: item.step,
                    viewModel: viewModel
                )
                
                if item.index < item.total - 1 {
                    Divider().padding(.leading, 40)
                }
            }
        }
        .background(AppColors.Background.gradientGray)
        .cornerRadius(10)
    }
}


private struct RouteModePickerView: View {
    let selectedMode: RouteTransportMode
    let isLoading: Bool
    let onSelect: (RouteTransportMode) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(RouteTransportMode.allCases) { mode in
                Button {
                    onSelect(mode)
                } label: {
                    Label(mode.title, systemImage: mode.icon)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(
                            selectedMode == mode
                                ? AppColors.Accent.primary
                                : AppColors.Background.gradientGray
                        )
                        .foregroundColor(
                            selectedMode == mode
                                ? AppColors.Accent.white
                                : AppColors.Text.primary
                        )
                        .clipShape(Capsule())
                }
                .disabled(isLoading || selectedMode == mode)
            }
        }
    }
}

private struct WalkingSafetyBannerView: View {
    var body: some View {
        Label {
            Text("A pé: atravesse somente na faixa, respeite o semáforo e olhe para os dois lados antes de atravessar.")
                .font(.caption)
                .multilineTextAlignment(.leading)
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill")
        }
        .foregroundColor(AppColors.Accent.danger)
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.Accent.warning.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    SellerDetailView(
        seller: Seller(
            id: "1", userId: "1", businessName: "Lanches do Zé",
            description: "Melhores lanches", isOnline: true,
            currentLocation: Location(latitude: -23.5505, longitude: -46.6333, address: "Rua Augusta, 123"),
            rating: 4.5, totalReviews: 42, isAvailableNow: true
        ),
        buyerCoordinate: CLLocationCoordinate2D(latitude: -23.5510, longitude: -46.6340)
    )
}
