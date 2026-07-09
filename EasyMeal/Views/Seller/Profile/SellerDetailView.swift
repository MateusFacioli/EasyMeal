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
            
            if viewModel.isLoadingSeller {
                loadingView
            } else {
                contentView
            }
        }
        .onAppear { viewModel.loadData() }
        .onDisappear { viewModel.cleanup() }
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
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }
    
    // MARK: - Loading
    private var loadingView: some View {
        VStack(spacing: 20) {
            Spacer()
            ProgressView().scaleEffect(1.5)
            Text("Carregando informações...")
                .font(.headline)
                .foregroundColor(.gray)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Content
    private var contentView: some View {
        ScrollView {
            VStack(spacing: 20) {
                sellerInfoView
                mapSectionView
                Spacer(minLength: 30)
            }
        }
    }
    
    // MARK: - Seller Info
    private var sellerInfoView: some View {
        VStack(spacing: 12) {
            Image(systemName: "storefront.circle.fill")
                .font(.system(size: 70))
                .foregroundColor(.blue)
            HStack(spacing: 12) {
                Text(viewModel.currentSeller.businessName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(viewModel.currentSeller.isOnline ? "🟢 Online" : "🔴 Offline")
                    .font(.caption)
                    .foregroundColor(viewModel.currentSeller.isOnline ? .green : .red)
            }
            
            if viewModel.currentSeller.safeRating > 0 {
                ratingView
            }
            
            if !viewModel.currentSeller.safeDescription.isEmpty {
                Text(viewModel.currentSeller.safeDescription)
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            if let distance = viewModel.currentSeller.distance {
                Label(viewModel.formatDistance(distance), systemImage: "location.fill")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.top, 8)
    }
    
    private var ratingView: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .foregroundColor(.yellow)
                .font(.caption)
            Text(String(format: "%.1f", viewModel.currentSeller.safeRating))
                .font(.subheadline)
                .fontWeight(.semibold)
            Text("(\(viewModel.currentSeller.safeTotalReviews))")
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
    
    // MARK: - Map Section
    private var mapSectionView: some View {
        VStack(alignment: .leading, spacing: 12) {
            routeHeaderView
            
            RouteMapViewRepresentable(
                region: $viewModel.region,
                annotations: viewModel.annotations,
                route: viewModel.route
            )
            .frame(height: 250)
            .cornerRadius(12)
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
        HStack {
            Text("📍 Localização")
                .font(.headline)
            Spacer()
            
            if viewModel.currentBuyerCoordinate != nil {
                Button(action: { viewModel.toggleRoute() }) {
                    HStack(spacing: 4) {
                        Image(systemName: viewModel.showRoute ? "xmark.circle.fill" : "map.fill")
                        Text(viewModel.showRoute ? "Ocultar Rota" : "Traçar Rota")
                    }
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(viewModel.showRoute ? Color.gray.opacity(0.15) : Color.blue.opacity(0.15))
                    .foregroundColor(viewModel.showRoute ? .gray : .blue)
                    .cornerRadius(8)
                }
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
                RouteInfoItem(icon: "arrow.triangle.turn.up.right.diamond.fill", value: dist, label: "Distância", color: .blue)
                Divider()
                    .frame(height: 40)
                RouteInfoItem(icon: "clock.fill", value: time, label: "Carro", color: .orange)
                Divider()
                    .frame(height: 40)
                RouteInfoItem(icon: "figure.walk", value: viewModel.walkingTime, label: "A pé", color: .green)
            }
            .padding()
            .background(Color.gray.opacity(0.08))
            .cornerRadius(12)
            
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
                .fill(Color.green)
                .frame(width: 6, height: 6)
                .blinkingEffect()
            Text("Ao vivo")
                .font(.caption2)
                .foregroundColor(.green)
        }
    }
    
    private var stepsToggleButton: some View {
        Button(action: { viewModel.showSteps.toggle() }) {
            HStack {
                Image(systemName: viewModel.showSteps ? "chevron.up" : "list.bullet")
                Text(viewModel.showSteps ? "Ocultar passos" : "Ver passo a passo")
            }
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.blue)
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
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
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
