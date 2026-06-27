//
//  ProfileImageView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 23/06/26.
//

import SwiftUI

struct ProfileImageView: View {
    let imageURL: String?
    let selectedImage: UIImage?
    let size: CGFloat
    let showCameraIcon: Bool
    let onTap: () -> Void
    
    init(
        imageURL: String? = nil,
        selectedImage: UIImage? = nil,
        size: CGFloat = 100,
        showCameraIcon: Bool = true,
        onTap: @escaping () -> Void = {}
    ) {
        self.imageURL = imageURL
        self.selectedImage = selectedImage
        self.size = size
        self.showCameraIcon = showCameraIcon
        self.onTap = onTap
    }
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Círculo de fundo
            Circle()
                .fill(Color.blue.opacity(0.1))
                .frame(width: size + 10, height: size + 10)
            
            // Imagem
            Group {
                if let selectedImage = selectedImage {
                    Image(uiImage: selectedImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else if let imageURL = imageURL,
                          let url = URL(string: imageURL) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        case .failure:
                            defaultPlaceholder
                        case .empty:
                            ProgressView()
                                .scaleEffect(0.8)
                        @unknown default:
                            defaultPlaceholder
                        }
                    }
                } else {
                    defaultPlaceholder
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Color.white, lineWidth: 3)
            )
            .shadow(color: .black.opacity(0.1), radius: 5, y: 3)
            
            // Ícone de câmera
            if showCameraIcon {
                Button(action: onTap) {
                    ZStack {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 32, height: 32)
                            .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
                        
                        Image(systemName: "camera.fill")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .offset(x: 4, y: 4)
            }
        }
    }
    
    private var defaultPlaceholder: some View {
        Image(systemName: "person.circle.fill")
            .resizable()
            .foregroundColor(.blue.opacity(0.3))
    }
}

// MARK: - Preview
struct ProfileImageView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 30) {
            ProfileImageView(size: 100)
            ProfileImageView(size: 150, showCameraIcon: true)
            ProfileImageView(selectedImage: nil, size: 200)
        }
        .padding()
    }
}
