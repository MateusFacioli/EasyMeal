//
//  DayScheduleCard.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 04/07/26.
//

import SwiftUI

struct DayScheduleCard: View {
    let dayName: String
    let schedules: [Schedule]
    let onDelete: (Schedule) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: AppIcons.Business.calendar).foregroundColor(AppColors.Accent.primary)
                Text(dayName).font(.headline)
                Spacer()
                Text("\(schedules.count) horário(s)").font(.caption).foregroundColor(AppColors.Accent.disabled)
            }
            
            ForEach(schedules) { schedule in
                ScheduleRowView(schedule: schedule, onDelete: { onDelete(schedule) })
            }
        }
        .padding()
        .background(AppColors.Background.secondary)
        .cornerRadius(10)
        .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
    }
}
