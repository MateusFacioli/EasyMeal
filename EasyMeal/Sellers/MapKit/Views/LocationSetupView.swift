//
//  LocationSetupView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import SwiftUI
import MapKit

struct LocationSetupView: View {
    @StateObject private var viewModel = LocationSetupViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            searchBarView
            
            if !viewModel.searchResults.isEmpty {
                searchResultsListView
            }
            
            mapView
            
            bottomControlsView
        }
        .alert("Erro", isPresented: $viewModel.showError) {
            Button("OK") {}
        } message: {
            Text(viewModel.errorMessage ?? "Erro desconhecido")
        }
        .onAppear { viewModel.checkLocationPermission() }
        .onChange(of: viewModel.shouldDismiss) { shouldDismiss in
            if shouldDismiss { dismiss() }
        }
    }
    
    // MARK: - Header
       private var headerView: some View {
           HStack {
               Text("Definir Localização")
                   .font(.headline)
                   .fontWeight(.bold)
               
               Spacer()
               
               Button("Fechar") {
                   dismiss()
               }
           }
           .padding(.horizontal)
           .padding(.top, 16)
           .padding(.bottom, 8)
           .background(AppColors.Background.secondary)
       }
    
    // MARK: - Search Bar
    private var searchBarView: some View {
        HStack {
            Image(systemName: AppIcons.TabBar.discover)
                .foregroundColor(AppColors.Accent.disabled)
            
            TextField("Buscar endereço ou local...", text: $viewModel.searchQuery)
                .textFieldStyle(.plain)
            
            if !viewModel.searchQuery.isEmpty {
                Button("Fechar") {
                    viewModel.clearSearch()
                }
            }
        }
        .padding(10)
        .background(AppColors.SystemGray.gray6)
        .cornerRadius(10)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    // MARK: - Search Results
    private var searchResultsListView: some View {
        List(viewModel.searchResults, id: \.self) { result in
            Button(action: { viewModel.searchLocation(result) }) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.title)
                        .font(.subheadline)
                        .foregroundColor(AppColors.Text.primary)
                    if !result.subtitle.isEmpty {
                        Text(result.subtitle)
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.disabled)
                    }
                }
            }
        }
        .listStyle(.plain)
        .frame(maxHeight: 180)
    }
    
    // MARK: - Map
    private var mapView: some View {
        ZStack(alignment: .center) {
            Map(
                coordinateRegion: $viewModel.region,
                showsUserLocation: true,
                annotationItems: viewModel.mapAnnotations
            ) { item in
                MapAnnotation(coordinate: item.coordinate) {
                    VStack(spacing: 0) {
                        Image(systemName: AppIcons.Location.pin)
                            .font(.title)
                            .foregroundColor(AppColors.Accent.danger)
                            .background(Circle().fill(AppColors.Accent.white).frame(width: 24, height: 24))
                        Image(systemName: AppIcons.Misc.arrowTriangle)
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.danger)
                            .offset(y: -2)
                    }
                }
            }
            
            // Ícone central fixo (indica onde será salvo)
            VStack(spacing: 0) {
                Image(systemName: AppIcons.Location.pin)
                    .font(.title)
                    .foregroundColor(AppColors.Accent.danger)
                    .shadow(radius: 3)
                Image(systemName: AppIcons.Misc.arrowTriangle)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.danger)
                    .offset(y: -3)
            }
        }
        .frame(maxHeight: 450)
    }
    
    // MARK: - Bottom Controls
    private var bottomControlsView: some View {
        VStack(spacing: 12) {
            // Coordenadas atuais
            if let location = viewModel.selectedLocation {
                HStack(spacing: 8) {
                    Image(systemName: AppIcons.Location.target)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                    Text("Lat: \(String(format: "%.6f", location.latitude))")
                        .font(.caption).foregroundColor(AppColors.Accent.disabled)
                    Text("Lng: \(String(format: "%.6f", location.longitude))")
                        .font(.caption).foregroundColor(AppColors.Accent.disabled)
                }
            }
            
            // Botão Salvar
            Button(action: { viewModel.saveLocation() }) {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(AppColors.Accent.white)
                } else {
                    HStack {
                        Image(systemName: AppIcons.Navigation.checkmark)
                        Text("Salvar Localização")
                            .fontWeight(.semibold)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppColors.Accent.primary)
            .disabled(viewModel.isLoading)
            .foregroundColor(AppColors.Accent.white)
            .cornerRadius(10)
            
            // Botão Usar Localização Atual
            Button(action: { viewModel.useCurrentLocation() }) {
                HStack {
                    if viewModel.isLocating {
                        ProgressView()
                            .controlSize(.small)
                        Text("Obtendo localização...")
                    } else {
                        Image(systemName: AppIcons.Location.currentLocation)
                        Text("Usar Minha Localização Atual")
                    }
                }
                .foregroundColor(AppColors.Accent.primary)
            }
            .disabled(viewModel.isLocating || viewModel.isLoading)
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10, corners: [.topLeft, .topRight])
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}

#Preview {
    NavigationView {
        LocationSetupView()
    }
}
