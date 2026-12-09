//
//  ForgotPasswordHeaderView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct ForgotPasswordHeaderView: View {
    let onClose: () -> Void

    var body: some View {
        HStack {
            Button("Fechar", action: onClose)
            Spacer()
        }
        .padding()
    }
}
