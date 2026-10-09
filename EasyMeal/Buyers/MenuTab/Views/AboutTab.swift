//
//  AboutTab.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//


import SwiftUI

struct AboutTab: View {
    let seller: Seller
    let userEmail: String
    let userPhone: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Descrição do Negócio
            VStack(alignment: .leading, spacing: 10) {
                Label {
                    Text("Sobre o Negócio")
                        .font(.headline)
                } icon: {
                    Image(systemName: AppIcons.Status.info)
                        .foregroundColor(AppColors.Accent.primary)
                }
                
                Text(seller.safeDescription.isEmpty ? "Nenhuma descrição fornecida." : seller.safeDescription)
                    .font(.body)
                    .foregroundColor(seller.safeDescription.isEmpty ? AppColors.Accent.disabled : AppColors.Text.primary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppColors.SystemGray.gray6)
                    .cornerRadius(10)
            }
            
            // Endereço
            VStack(alignment: .leading, spacing: 10) {
                Label {
                    Text("Endereço")
                        .font(.headline)
                } icon: {
                    Image(systemName: AppIcons.Location.currentLocation)
                        .foregroundColor(AppColors.Accent.danger)
                }
                
                if let location = seller.currentLocation, let address = location.address, !address.isEmpty {
                    Text(address)
                        .font(.body)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColors.SystemGray.gray6)
                        .cornerRadius(10)
                } else {
                    Text("Endereço não informado")
                        .font(.body)
                        .foregroundColor(AppColors.Accent.disabled)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColors.SystemGray.gray6)
                        .cornerRadius(10)
                }
            }
            
            // Contato
            VStack(alignment: .leading, spacing: 10) {
                Label {
                    Text("Contato")
                        .font(.headline)
                } icon: {
                    Image(systemName: AppIcons.Communication.phone)
                        .foregroundColor(AppColors.Accent.secondary)
                }
                
                HStack {
                    Image(systemName: AppIcons.Communication.email)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                        .frame(width: 20)
                    
                    Text(userEmail)
                        .font(.body)
                    
                    Spacer()
                    
                    Button(action: {
                        sendEmail()
                    }) {
                        Image(systemName: AppIcons.Communication.paper)
                            .foregroundColor(AppColors.Accent.primary)
                    }
                }
                .padding()
                .background(AppColors.SystemGray.gray6)
                .cornerRadius(10)
                
                HStack {
                    Image(systemName: AppIcons.Communication.phone)
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                        .frame(width: 20)
                    
                    Text(userPhone.formattedPhoneNumber)
                        .font(.body)
                    
                    Spacer()
                    
                    Button(action: {
                        makePhoneCall()
                    }) {
                        Image(systemName: AppIcons.Communication.phoneCircle)
                            .foregroundColor(AppColors.Accent.secondary)
                    }
                }
                .padding()
                .background(AppColors.SystemGray.gray6)
                .cornerRadius(10)
            }
            
            // Horário de Funcionamento (Resumo)
            if !seller.hasSchedules {
                VStack(alignment: .leading, spacing: 10) {
                    Label {
                        Text("Funcionamento")
                            .font(.headline)
                    } icon: {
                        Image(systemName: AppIcons.TabBar.clock)
                            .foregroundColor(AppColors.Accent.tertiary)
                    }
                    
                    let today = Calendar.current.component(.weekday, from: Date())
                    if let todaySchedule = seller.safeSchedules.first(where: { $0.dayOfWeek == today && $0.isActive }) {
                        HStack {
                            Image(systemName: AppIcons.Navigation.checkmark)
                                .font(.caption)
                                .foregroundColor(AppColors.Accent.secondary)
                            
                            Text("Aberto hoje")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(AppColors.Accent.secondary)
                            
                            Spacer()
                            
                            Text("\(todaySchedule.startTime, style: .time) - \(todaySchedule.endTime, style: .time)")
                                .font(.subheadline)
                        }
                        .padding()
                        .background(AppColors.Background.gradientGreen)
                        .cornerRadius(10)
                    } else {
                        HStack {
                            Image(systemName: AppIcons.Navigation.close)
                                .font(.caption)
                                .foregroundColor(AppColors.Accent.danger)
                            
                            Text("Fechado hoje")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(AppColors.Accent.danger)
                            
                            Spacer()
                            
                            Text("Ver horários completos")
                                .font(.caption)
                                .foregroundColor(AppColors.Accent.primary)
                        }
                        .padding()
                        .background(AppColors.Background.gradientRed)
                        .cornerRadius(10)
                    }
                }
            }
            
            // Distância (se disponível)
            if let distance = seller.distance {
                VStack(alignment: .leading, spacing: 10) {
                    Label {
                        Text("Distância")
                            .font(.headline)
                    } icon: {
                        Image(systemName: AppIcons.Navigation.walk)
                            .foregroundColor(AppColors.Accent.prepared)
                    }
                    
                    HStack {
                        Image(systemName: AppIcons.Location.currentLocation)
                            .font(.caption)
                            .foregroundColor(AppColors.Accent.prepared)
                        
                        Text(String(format: "Aproximadamente %.1f km de você", distance))
                            .font(.body)
                        
                        Spacer()
                        
                        Button(action: {
                            // Abrir mapa
                        }) {
                            Text("Ver rota")
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(AppColors.Accent.primary)
                                .foregroundColor(AppColors.Accent.white)
                                .cornerRadius(10)
                        }
                    }
                    .padding()
                    .background(AppColors.Background.gradientPurple)
                    .cornerRadius(10)
                }
            }
        }
    }
    
    private func sendEmail() {
        if let url = URL(string: "mailto:\(userEmail)") {
            UIApplication.shared.open(url)
        }
    }
    
    private func makePhoneCall() {
        let phone = userPhone.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
        if let url = URL(string: "tel://\(phone)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Preview
struct AboutTab_Previews: PreviewProvider {
    static var previews: some View {
        let mockSeller = Seller(
            id: "1",
            userId: "1",
            businessName: "Lanches do Zé",
            description: "Os melhores lanches da região, feitos com ingredientes frescos e muito amor. Há mais de 10 anos servindo qualidade.",
            isOnline: true,
            currentLocation: Location(latitude: -23.5505, longitude: -46.6333, address: "Rua Exemplo, 123 - Centro, São Paulo - SP"),
            schedules: [
                Schedule(
                    id: "1",
                    dayOfWeek: 2,
                    startTime: Date(),
                    endTime: Date().addingTimeInterval(28800),
                    location: Location(latitude: 0, longitude: 0),
                    isActive: true
                )
            ],
            menuId: nil,
            rating: 4.5,
            totalReviews: 42,
            isAvailableNow: true,
            profileImageURL: nil
        )
        
        ScrollView {
            AboutTab(
                seller: mockSeller,
                userEmail: "lanches@ze.com",
                userPhone: "11999999999"
            )
            .padding()
        }
        .previewLayout(.sizeThatFits)
    }
}
