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
                Image(systemName: "calendar").foregroundColor(.blue)
                Text(dayName).font(.headline)
                Spacer()
                Text("\(schedules.count) horário(s)").font(.caption).foregroundColor(.gray)
            }
            
            ForEach(schedules) { schedule in
                ScheduleRowView(schedule: schedule, onDelete: { onDelete(schedule) })
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
}
