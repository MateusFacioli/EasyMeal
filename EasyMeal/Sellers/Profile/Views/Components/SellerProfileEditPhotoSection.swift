//
//  SellerProfileEditPhotoSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//


import SwiftUI
import PhotosUI

struct SellerProfileEditPhotoSection: View {
    @ObservedObject var viewModel: EditSellerProfileViewModel
    @Binding var selectedPhoto: PhotosPickerItem?

    var body: some View {
        Section(header: Text("Foto do Perfil")) {
            HStack {
                Spacer()

                VStack {
                    if let profileImage = viewModel.profileImage {
                        Image(uiImage: profileImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: AppIcons.Business.storeCircle)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 100, height: 100)
                            .foregroundColor(AppColors.Accent.primary)
                    }

                    PhotosPicker(
                        selection: $selectedPhoto,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Text("Escolher Foto")
                            .font(.caption)
                    }
                    .onChange(of: selectedPhoto) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self),
                               let image = UIImage(data: data) {
                                viewModel.profileImage = image
                            }
                        }
                    }
                }

                Spacer()
            }
            .padding(.vertical)
        }
    }
}
