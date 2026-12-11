//
//  ScheduleTab.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//


import SwiftUI
import MapKit
import Foundation

struct ScheduleTab: View {
    let seller: Seller
    @State private var selectedDate = Date()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if seller.hasSchedules {
                VStack(spacing: 20) {
                    Image(systemName: AppIcons.Document.calendar)
                        .font(.system(size: 50))
                        .foregroundColor(AppColors.Accent.disabled)
                    
                    Text("Horários não configurados")
                        .font(.headline)
                        .foregroundColor(AppColors.Accent.disabled)
                    
                    Text("Este comerciante ainda não definiu seus horários de atendimento")
                        .font(.caption)
                        .foregroundColor(AppColors.Accent.disabled)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, minHeight: 300)
                .padding()
            } else {
                // Status de funcionamento hoje
                let today = Calendar.current.component(.weekday, from: Date())
                let todaySchedule = seller.safeSchedules.first { $0.dayOfWeek == today && $0.isActive }
                
                VStack(alignment: .leading, spacing: 12) {
                    Label {
                        Text("Funcionamento Hoje")
                            .font(.headline)
                    } icon: {
                        Image(systemName: AppIcons.Document.calendarIcon)
                            .foregroundColor(AppColors.Accent.primary)
                    }
                    
                    if let schedule = todaySchedule {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Circle()
                                        .fill(AppColors.Accent.secondary)
                                        .frame(width: 8, height: 8)
                                    
                                    Text("Aberto")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundColor(AppColors.Accent.secondary)
                                }
                                
                                Text("\(schedule.startTime, style: .time) - \(schedule.endTime, style: .time)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                
                                if let address = schedule.location.address {
                                    Label(address, systemImage: AppIcons.Location.currentLocation)
                                        .font(.caption)
                                        .foregroundColor(AppColors.Accent.disabled)
                                }
                            }
                            
                            Spacer()
                            
                            if schedule.isActive {
                                Image(systemName: AppIcons.Misc.seal)
                                    .font(.largeTitle)
                                    .foregroundColor(AppColors.Background.gradientGreen)
                            }
                        }
                        .padding()
                        .background(AppColors.Background.gradientGreen)
                        .cornerRadius(10)
                    } else {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Circle()
                                        .fill(AppColors.Accent.danger)
                                        .frame(width: 8, height: 8)
                                    
                                    Text("Fechado hoje")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundColor(AppColors.Accent.danger)
                                }
                                
                                Text("Não há atendimento hoje")
                                    .font(.body)
                                    .foregroundColor(AppColors.Accent.disabled)
                            }
                            
                            Spacer()
                            
                            Image(systemName: AppIcons.Misc.xmarkSeal)
                                .font(.largeTitle)
                                .foregroundColor(AppColors.Background.gradientRed)
                        }
                        .padding()
                        .background(AppColors.Background.gradientRed)
                        .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
                
                // Horários da Semana
                VStack(alignment: .leading, spacing: 12) {
                    Label {
                        Text("Horários da Semana")
                            .font(.headline)
                    } icon: {
                        Image(systemName: AppIcons.Business.schedule)
                            .foregroundColor(AppColors.Accent.primary)
                    }
                    
                    VStack(spacing: 8) {
                        ForEach([1, 2, 3, 4, 5, 6, 7], id: \.self) { (day: Int) in
                            if let schedule = seller.safeSchedules.first(where: { $0.dayOfWeek == day }) {
                                WeekDayRow(
                                    dayName: schedule.dayName,
                                    hours: "\(schedule.startTime) - \(schedule.endTime)",
                                    location: schedule.location.address,
                                    isActive: schedule.isActive,
                                    isToday: day == today
                                )
                            } else {
                                WeekDayRow(
                                    dayName: getDayName(for: day),
                                    hours: "Fechado",
                                    location: nil,
                                    isActive: false,
                                    isToday: day == today
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                // Ações
                VStack(spacing: 12) {
                    Button(action: {
                        addToCalendar()
                    }) {
                        HStack {
                            Image(systemName: AppIcons.Business.calendarPlus)
                            Text("Adicionar horários ao calendário")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.Accent.primary)
                        .foregroundColor(AppColors.Accent.white)
                        .cornerRadius(10)
                    }
                    
                    if let location = seller.currentLocation {
                        Button(action: {
                            openMaps(location: location)
                        }) {
                            HStack {
                                Image(systemName: AppIcons.Location.route)
                                Text("Ver localização no mapa")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.Accent.secondary)
                            .foregroundColor(AppColors.Accent.white)
                            .cornerRadius(10)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 20)
            }
        }
        .padding(.vertical)
    }
    
    private func getDayName(for day: Int) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "pt_BR")
        return dateFormatter.weekdaySymbols[day - 1]
    }
    
    private func addToCalendar() {
        //MARK: TODO MATT Implementar adição ao calendário nativo
        // Usar EventKit para adicionar eventos ao calendário
        print("Adicionar horários ao calendário")
    }
    
    private func openMaps(location: Location) {
        let coordinate = location.coordinate
        let url = URL(string: "maps://?saddr=&daddr=\(coordinate.latitude),\(coordinate.longitude)")
        
        if let url = url, UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            // Fallback para Apple Maps web
            let webUrl = URL(string: "https://maps.apple.com/?daddr=\(coordinate.latitude),\(coordinate.longitude)")
            if let webUrl = webUrl {
                UIApplication.shared.open(webUrl)
            }
        }
    }
}
