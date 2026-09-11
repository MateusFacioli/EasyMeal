//
//  OrderTimeline.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI

struct OrderTimeline: View {
    let status: OrderStatus
    
    var body: some View {
        HStack(spacing: 0) {
            TimelineStep(
                icon: AppIcons.TabBar.ordersIcon,
                label: "Pedido",
                isCompleted: true,
                isCurrent: status == .pending
            )
            
            Rectangle()
                .fill(status.rawValue != "Pendente" ? AppColors.Accent.secondary : AppColors.Accent.disabled)
                .frame(height: 2)
            
            TimelineStep(
                icon: AppIcons.Navigation.checkmarkCircle,
                label: "Confirmado",
                isCompleted: status.rawValue != "Pendente",
                isCurrent: status == .confirmed
            )
            
            Rectangle()
                .fill(status.rawValue == "Preparando" || status.rawValue == "Pronto" || status.rawValue == "Entregue" ? AppColors.Accent.secondary : AppColors.Accent.disabled)
                .frame(height: 2)
            
            TimelineStep(
                icon: AppIcons.Misc.timer,
                label: "Preparando",
                isCompleted: status.rawValue == "Preparando" || status.rawValue == "Pronto" || status.rawValue == "Entregue",
                isCurrent: status == .preparing
            )
            
            Rectangle()
                .fill(status.rawValue == "Pronto" || status.rawValue == "Entregue" ? AppColors.Accent.secondary : AppColors.Accent.disabled)
                .frame(height: 2)
            
            TimelineStep(
                icon: AppIcons.Navigation.checkmarkIcon,
                label: "Concluído",
                isCompleted: status.rawValue == "Pronto" || status.rawValue == "Entregue",
                isCurrent: status == .ready || status == .delivered
            )
        }
        .padding(.horizontal, 5)
    }
}
