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
               
               Button(action: { dismiss() }) {
                   Image(systemName: "xmark.circle.fill")
                       .font(.title2)
                       .foregroundColor(.gray)
               }
           }
           .padding(.horizontal)
           .padding(.top, 16)
           .padding(.bottom, 8)
           .background(Color(.systemBackground))
       }
    
    // MARK: - Search Bar
    private var searchBarView: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Buscar endereço ou local...", text: $viewModel.searchQuery)
                .textFieldStyle(.plain)
            
            if !viewModel.searchQuery.isEmpty {
                Button(action: { viewModel.clearSearch() }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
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
                        .foregroundColor(.primary)
                    if !result.subtitle.isEmpty {
                        Text(result.subtitle)
                            .font(.caption)
                            .foregroundColor(.gray)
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
                        Image(systemName: "mappin.circle.fill")
                            .font(.title)
                            .foregroundColor(.red)
                            .background(Circle().fill(.white).frame(width: 24, height: 24))
                        Image(systemName: "arrowtriangle.down.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                            .offset(y: -2)
                    }
                }
            }
            
            // Ícone central fixo (indica onde será salvo)
            VStack(spacing: 0) {
                Image(systemName: "mappin.circle.fill")
                    .font(.title)
                    .foregroundColor(.red)
                    .shadow(radius: 3)
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.caption)
                    .foregroundColor(.red)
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
                    Image(systemName: "target")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("Lat: \(String(format: "%.6f", location.latitude))")
                        .font(.caption).foregroundColor(.gray)
                    Text("Lng: \(String(format: "%.6f", location.longitude))")
                        .font(.caption).foregroundColor(.gray)
                }
            }
            
            // Botão Salvar
            Button(action: { viewModel.saveLocation() }) {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Salvar Localização")
                            .fontWeight(.semibold)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            // Botão Usar Localização Atual
            Button(action: { viewModel.useCurrentLocation() }) {
                HStack {
                    Image(systemName: "location.fill")
                    Text("Usar Minha Localização Atual")
                }
                .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(20, corners: [.topLeft, .topRight])
        .shadow(color: .black.opacity(0.1), radius: 10, y: -2)
    }
}

#Preview {
    NavigationView {
        LocationSetupView()
    }
}
