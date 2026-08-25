//
//  ProfileHeaderSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 25/06/26.
//

import SwiftUI

struct ProfileHeaderSection: View {
    let user: UserModel
    @Binding var selectedImage: UIImage?
    let isUploadingImage: Bool
    let onCameraTap: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            PageToolbarView(
                title: "Perfil",
                subtitle: "Altere seus dados da conta",
                icon: "person.fill",
                userType: .buyer
            )
            .padding(10)
            ZStack(alignment: .bottom) {
                VStack(spacing: 12) {
                    ProfileImageView(
                        imageURL: user.profileImageURL,
                        selectedImage: selectedImage,
                        size: 100,
                        showCameraIcon: true,
                        onTap: onCameraTap
                    )
                    .padding(.top, 30)
                    
                    if isUploadingImage {
                        ProgressView("Enviando foto...")
                            .font(.caption2)
                            .foregroundColor(.white)
                    }
                    
                    UserInfoView(user: user)
                }
            }
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Subcomponents
private struct UserInfoView: View {
    let user: UserModel
    
    var body: some View {
        VStack(spacing: 4) {
            Text(user.name)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.appTextPrimary)
            
            Text(user.email)
                .font(.caption)
                .foregroundColor(.appTextSecondary)
            
            if let address = user.address, !address.isEmpty {
                AddressView(address: address)
            }
            
            UserTypeBadge(type: "Cliente", color: .appSuccess)
                .padding(.top, 4)
        }
    }
}

private struct AddressView: View {
    let address: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "mappin.circle.fill")
                .font(.caption2)
                .foregroundColor(.appAccent)
            Text(address)
                .font(.caption2)
                .foregroundColor(.appTextSecondary)
        }
    }
}

private struct UserTypeBadge: View {
    let type: String
    let color: Color
    
    var body: some View {
        Text(type)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundColor(color)
            .cornerRadius(12)
    }
}
