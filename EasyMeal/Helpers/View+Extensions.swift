//
//  View+Extensions.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 10/02/26.
//


import SwiftUI

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
    
    func statusColor(for status: OrderStatus) -> Color {
        switch status {
        case .pending: return AppColors.Accent.tertiary
        case .confirmed: return AppColors.Accent.primary
        case .preparing: return AppColors.Accent.prepared
        case .ready: return AppColors.Accent.secondary
        case .delivered: return AppColors.Accent.disabled
        case .cancelled: return AppColors.Accent.danger
        }
    }
    
    // MARK: - Efeito de piscar para "Ao vivo"
    func blinkingEffect() -> some View {
        self.modifier(BlinkingModifier())
    }
}

struct BlinkingModifier: ViewModifier {
    @State private var isVisible = true
    
    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0.3)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.8).repeatForever()) {
                    isVisible = false
                }
            }
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

extension Double {
    var formattedAsCurrency: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: NSNumber(value: self)) ?? "R$ \(self)"
    }
}

extension String {
    var formattedPhoneNumber: String {
        let numbers = self.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        if numbers.count == 11 {
            return "(\(numbers.prefix(2))) \(numbers.dropFirst(2).prefix(5))-\(numbers.dropFirst(7))"
        } else if numbers.count == 10 {
            return "(\(numbers.prefix(2))) \(numbers.dropFirst(2).prefix(4))-\(numbers.dropFirst(6))"
        }
        return self
    }
}
//MARK: TODO MATT REMOVER VERIFICAR
extension OrderStatus {
    var color: Color {
        switch self {
        case .pending: return AppColors.Accent.tertiary
        case .confirmed: return AppColors.Accent.primary
        case .preparing: return AppColors.Accent.prepared
        case .ready: return AppColors.Accent.secondary
        case .delivered: return AppColors.Accent.disabled
        case .cancelled: return AppColors.Accent.danger
        }
    }
    
    var icon: String {
        switch self {
        case .pending: return "clock.fill"
        case .confirmed: return "checkmark.circle.fill"
        case .preparing: return "flame.fill"
        case .ready: return "bag.fill"
        case .delivered: return "checkmark.seal.fill"
        case .cancelled: return "xmark.circle.fill"
        }
    }
}
