//
//  ImagePickerView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 23/06/26.
//

import SwiftUI
import PhotosUI
import UIKit

// MARK: - Image Picker with Camera & Gallery
struct ImagePickerView: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Binding var isPresented: Bool
    let sourceType: UIImagePickerController.SourceType
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePickerView
        
        init(_ parent: ImagePickerView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.image = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.image = originalImage
            }
            parent.isPresented = false
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.isPresented = false
        }
    }
}

// MARK: - PHPicker (Gallery iOS 14+)
struct PhotoPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Binding var isPresented: Bool
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter = .images
        
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: PhotoPicker
        
        init(_ parent: PhotoPicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            guard let provider = results.first?.itemProvider else {
                parent.isPresented = false
                return
            }
            
            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { image, error in
                    DispatchQueue.main.async {
                        self.parent.image = image as? UIImage
                        self.parent.isPresented = false
                    }
                }
            } else {
                parent.isPresented = false
            }
        }
    }
}

// MARK: - Image Picker Action Sheet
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

extension View {
    func imagePickerSheet(isPresented: Binding<Bool>, selectedImage: Binding<UIImage?>) -> some View {
        modifier(ImagePickerActionSheet(isPresented: isPresented, selectedImage: selectedImage))
    }
}
