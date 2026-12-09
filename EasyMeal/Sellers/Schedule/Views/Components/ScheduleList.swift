//
//  ScheduleList.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct ScheduleList: View {
    @ObservedObject var viewModel: WeeklyScheduleViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(viewModel.groupedSchedules, id: \.dayNumber) { group in
                    DayScheduleCard(
                        dayName: group.dayName,
                        schedules: group.schedules,
                        onDelete: viewModel.removeSchedule
                    )
                }
            }
            .padding()
        }
    }
}
