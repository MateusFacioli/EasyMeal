//
//  ScheduleRow.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct ScheduleRow: View {
    let schedule: Schedule
    
    var body: some View {
        HStack {
            Image(systemName: "clock.fill")
                .foregroundColor(.orange)
                .font(.caption)
            
            Text("\(schedule.startTime, style: .time) - \(schedule.endTime, style: .time)")
                .font(.subheadline)
                .fontWeight(.medium)
                
                if let address = schedule.location.placeName ?? schedule.location.address {
                    Text(address)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(1)
                }
        }
        .padding(.vertical, 4)
    }
}
