//
//  SellerProfileSetupView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//

import SwiftUI
import FirebaseAuth

struct SellerProfileSetupView: View {
    @StateObject private var viewModel = SellerProfileViewModel()
    @State private var showLocationSetup = false
    @State private var showScheduleSetup = false
    @State private var showMenuSetup = false
    @State private var localDescription = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                // Header
                Text("Configuração do Perfil")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.top)
                
                // Status Online/Offline
                VStack(spacing: 15) {
                    Text("Status do Negócio")
                        .font(.headline)
                    
                    Toggle(isOn: $viewModel.isOnline) {
                        HStack {
                            Image(systemName: viewModel.isOnline ? AppIcons.Navigation.checkmark : AppIcons.Navigation.close)
                                .foregroundColor(viewModel.isOnline ? AppColors.Accent.secondary : AppColors.Accent.danger)
                            Text(viewModel.isOnline ? "Online" : "Offline")
                                .fontWeight(.medium)
                        }
                    }
                    .onChange(of: viewModel.isOnline) { newValue in
                        viewModel.updateOnlineStatus(newValue)
                    }
                    .padding()
                    .background(AppColors.Background.gradientGray)
                    .cornerRadius(10)
                }
                .padding(.horizontal)
                
                // Configurações Rápidas
                VStack(spacing: 15) {
                    Text("Configurações")
                        .font(.headline)
                    
                    // Localização
                    Button(action: { showLocationSetup = true }) {
                        HStack {
                            Image(systemName: AppIcons.Location.pin)
                                .foregroundColor(AppColors.Accent.primary)
                                .font(.title2)
                            VStack(alignment: .leading) {
                                Text("Localização")
                                    .fontWeight(.medium)
                                Text("Defina onde você atende")
                                    .font(.caption)
                                    .foregroundColor(AppColors.Accent.disabled)
                            }
                            Spacer()
                            Image(systemName: AppIcons.Misc.chevronRight)
                        }
                        .padding()
                        .background(AppColors.Background.gradientBlue)
                        .cornerRadius(10)
                    }
                    
                    // Horários
                    Button(action: { showScheduleSetup = true }) {
                        HStack {
                            Image(systemName: AppIcons.TabBar.clock)
                                .foregroundColor(AppColors.Accent.tertiary)
                                .font(.title2)
                            VStack(alignment: .leading) {
                                Text("Horários")
                                    .fontWeight(.medium)
                                Text("Defina quando você atende")
                                    .font(.caption)
                                    .foregroundColor(AppColors.Accent.disabled)
                            }
                            Spacer()
                            Image(systemName: AppIcons.Misc.chevronRight)
                        }
                        .padding()
                        .background(AppColors.Background.gradientOrange)
                        .cornerRadius(10)
                    }
                    
                    // Cardápio
                    Button(action: { showMenuSetup = true }) {
                        HStack {
                            Image(systemName: AppIcons.Business.menu)
                                .foregroundColor(AppColors.Accent.secondary)
                                .font(.title2)
                            VStack(alignment: .leading) {
                                Text("Cardápio")
                                    .fontWeight(.medium)
                                Text("Adicione seus produtos")
                                    .font(.caption)
                                    .foregroundColor(AppColors.Accent.disabled)
                            }
                            Spacer()
                            Image(systemName: AppIcons.Misc.chevronRight)
                        }
                        .padding()
                        .background(AppColors.Background.gradientGreen)
                        .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
                
                // Descrição do Negócio
                VStack(alignment: .leading, spacing: 10) {
                    Text("Descrição do Negócio")
                        .font(.headline)
                    
                    TextEditor(text: $localDescription)
                        .frame(height: 100)
                        .padding(4)
                        .background(AppColors.Background.gradientGray)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(AppColors.Background.gradientGray, lineWidth: 1)
                        )
                    
                    Button("Salvar Descrição") {
                        viewModel.updateDescription(localDescription)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(AppColors.Accent.primary)
                    .foregroundColor(AppColors.Accent.white)
                    .cornerRadius(10)
                }
                .padding(.horizontal)
                
                // Localização Atual
                if let location = viewModel.seller?.currentLocation {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Localização Atual")
                            .font(.headline)
                        
                        HStack {
                            Image(systemName: AppIcons.Location.currentLocation)
                                .foregroundColor(AppColors.Accent.danger)
                            VStack(alignment: .leading) {
                                Text(location.placeName ?? "Local não identificado")
                                    .fontWeight(.medium)
                                if let address = location.address {
                                    Text(address)
                                        .font(.caption)
                                        .foregroundColor(AppColors.Accent.disabled)
                                }
                                Text("Lat: \(String(format: "%.6f", location.latitude))")
                                    .font(.caption2)
                                    .foregroundColor(AppColors.Accent.disabled)
                                Text("Lng: \(String(format: "%.6f", location.longitude))")
                                    .font(.caption2)
                                    .foregroundColor(AppColors.Accent.disabled)
                            }
                            Spacer()
                        }
                        .padding()
                        .background(AppColors.Background.gradientRed)
                        .cornerRadius(10)
                    }
                    .padding(.horizontal)
                }
                
                // Botão Atualizar Localização
                Button(action: { viewModel.updateOnlineStatus(true) }) {
                    HStack {
                        Image(systemName: AppIcons.Location.currentLocation)
                        Text("Ficar Online (Atualiza Localização)")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppColors.Accent.primary)
                    .foregroundColor(AppColors.Accent.white)
                    .cornerRadius(10)
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
        }
        .navigationBarTitle("", displayMode: .inline)
        .sheet(isPresented: $showLocationSetup, onDismiss: {
            if let userId = FirebaseService.shared.currentUser?.uid {
                viewModel.loadSellerProfile(userId: userId)
            }
        }) {
            LocationSetupView()
        }
        .sheet(isPresented: $showScheduleSetup) {
            ScheduleSetupView()
        }
        .sheet(isPresented: $showMenuSetup) {
            MenuSetupView()
        }
        .onAppear {
            if let userId = FirebaseService.shared.currentUser?.uid {
                viewModel.loadSellerProfile(userId: userId)
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if let description = viewModel.seller?.description {
                    localDescription = description
                }
            }
        }
        .onChange(of: viewModel.isLoading) { isLoading in
            if !isLoading, let description = viewModel.seller?.description {
                localDescription = description
            }
        }
    }
}

#Preview {
    SellerProfileSetupView()
}
