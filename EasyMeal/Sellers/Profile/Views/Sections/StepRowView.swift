//
//  StepRowView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 03/07/26.
//
import SwiftUI
import MapKit
import Combine

struct StepRowView: View {
    let index: Int
    let total: Int
    let step: MKRoute.Step
    let viewModel: SellerDetailViewModel
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            stepIconView
            stepInfoView
            Spacer()
        }
        .padding(.vertical, 10).padding(.horizontal, 12)
    }
    
    private var stepIconView: some View {
        ZStack {
            Circle()
                .fill(index == 0 ? AppColors.Accent.secondary : AppColors.Background.gradientBlue)
                .frame(width: 28, height: 28)
            
            if index == 0 {
                Image(systemName: AppIcons.Location.currentLocation).font(.caption2).foregroundColor(AppColors.Accent.white)
            } else if index == total - 1 {
                Image(systemName: AppIcons.Misc.flagCheck).font(.caption2).foregroundColor(AppColors.Accent.primary)
            } else {
                Image(systemName: viewModel.directionIcon(for: step.instructions))
                    .font(.caption2).foregroundColor(AppColors.Accent.primary)
            }
        }
    }
    
    private var stepInfoView: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(step.instructions).font(.caption).lineLimit(2)

            if let safetyNotice = viewModel.walkingSafetyNotice(for: step) {
                Label(safetyNotice, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption2)
                    .foregroundColor(AppColors.Accent.warning)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if step.distance > 0 {
                Text(viewModel.formatDistance(step.distance))
                    .font(.caption2).foregroundColor(AppColors.Accent.disabled)
            }
        }
    }
}
