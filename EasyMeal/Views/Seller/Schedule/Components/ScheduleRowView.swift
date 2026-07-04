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
                    Image(systemName: "clock.fill").font(.caption).foregroundColor(.orange)
                    Text("\(formatTime(schedule.startTime)) - \(formatTime(schedule.endTime))")
                        .font(.subheadline).fontWeight(.medium)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill").font(.caption).foregroundColor(.red)
                    Text(schedule.location.placeName ?? schedule.location.address ?? "Local")
                        .font(.caption).foregroundColor(.gray).lineLimit(1)
                }
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "trash.fill").font(.caption).foregroundColor(.red)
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
