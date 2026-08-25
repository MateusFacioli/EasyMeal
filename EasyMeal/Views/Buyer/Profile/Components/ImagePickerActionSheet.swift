//
//  ImagePickerActionSheet.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 24/08/26.
//

import SwiftUI
import PhotosUI
import UIKit

struct ImagePickerActionSheet: ViewModifier {
    @Binding var isPresented: Bool
    @Binding var selectedImage: UIImage?
    @State private var showCamera = false
    @State private var showGallery = false
    @State private var showPhotoPicker = false
    
    func body(content: Content) -> some View {
        content
            .confirmationDialog("Foto de Perfil", isPresented: $isPresented, titleVisibility: .visible) {
                Button("Tirar Foto") {
                    showCamera = true
                }
                
                Button("Escolher da Galeria") {
                    if #available(iOS 14, *) {
                        showPhotoPicker = true
                    } else {
                        showGallery = true
                    }
                }
                
                if selectedImage != nil {
                    Button("Remover Foto", role: .destructive) {
                        selectedImage = nil
                    }
                }
                
                Button("Cancelar", role: .cancel) {}
            }
            .sheet(isPresented: $showCamera) {
                ImagePickerView(image: $selectedImage, isPresented: $showCamera, sourceType: .camera)
            }
            .sheet(isPresented: $showGallery) {
                ImagePickerView(image: $selectedImage, isPresented: $showGallery, sourceType: .photoLibrary)
            }
            .sheet(isPresented: $showPhotoPicker) {
                PhotoPicker(image: $selectedImage, isPresented: $showPhotoPicker)
            }
    }
}
