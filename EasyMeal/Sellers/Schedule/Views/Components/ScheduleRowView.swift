//
//  ScheduleRowView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 04/07/26.
//

import SwiftUI

struct ScheduleRowView: View {
    let schedule: Schedule
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: AppIcons.TabBar.clock).font(.caption).foregroundColor(AppColors.Accent.tertiary)
                    Text("\(formatTime(schedule.startTime)) - \(formatTime(schedule.endTime))")
                        .font(.subheadline).fontWeight(.medium)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: AppIcons.Location.pin).font(.caption).foregroundColor(AppColors.Accent.danger)
                    Text(schedule.location.placeName ?? schedule.location.address ?? "Local")
                        .font(.caption).foregroundColor(AppColors.Accent.disabled).lineLimit(1)
                }
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: AppIcons.Navigation.delete).font(.caption).foregroundColor(AppColors.Accent.danger)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatTime(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }
}
