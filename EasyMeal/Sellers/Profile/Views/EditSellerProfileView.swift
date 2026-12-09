//
//  EditSellerProfileView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
import PhotosUI

struct EditSellerProfileView: View {
    @StateObject private var viewModel = EditSellerProfileViewModel()
    @Environment(\.presentationMode) private var presentationMode
    @State private var selectedPhoto: PhotosPickerItem?
    var body: some View {
        NavigationView {
            Form {
                SellerProfileEditPhotoSection(
                    viewModel: viewModel,
                    selectedPhoto: $selectedPhoto
                )

                SellerProfileFormSection(viewModel: viewModel)

                Section {
                    Button("Atualizar Localização Atual") {
                        viewModel.updateLocation { _ in }
                    }
                }
            }
            .navigationTitle("Editar Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancelar") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Salvar") {
                    viewModel.saveChanges {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .disabled(!viewModel.hasChanges || viewModel.isLoading)
            )
            .overlay {
                if viewModel.isLoading {
                    ProgressView("Carregando...") 
                        .scaleEffect(1.5)
                }
            }
            .alert("Erro", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
            .alert("Sucesso", isPresented: .constant(viewModel.successMessage != nil)) {
                Button("OK") {
                    viewModel.successMessage = nil
                }
            } message: {
                if let success = viewModel.successMessage {
                    Text(success)
                }
            }
            .onAppear {
                viewModel.loadProfile()
            }
        }
    }
}
