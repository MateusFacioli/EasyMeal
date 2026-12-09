//
//  SellerDashboardSchedulesSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct SellerDashboardSchedulesSection: View {
    let schedules: [Schedule]
    let onShowAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Horários de Hoje")
                    .font(.headline)

                Spacer()

                Button("Ver Todos", action: onShowAll)
                    .font(.caption)
                    .foregroundColor(AppColors.Accent.primary)
            }

            VStack(spacing: 8) {
                ForEach(schedules) { schedule in
                    ScheduleRow(schedule: schedule)
                }
            }
            .padding()
            .background(AppColors.Background.secondary)
            .cornerRadius(10)
            .shadow(color: AppColors.Accent.disabled, radius: 1, x: 0, y: 1)
        }
        .padding(.horizontal)
    }
}
