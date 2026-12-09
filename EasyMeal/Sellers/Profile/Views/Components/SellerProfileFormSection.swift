//
//  SellerProfileFormSection.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI

struct SellerProfileFormSection: View {
    @ObservedObject var viewModel: EditSellerProfileViewModel

    var body: some View {
        Section(header: Text("Informações do Negócio")) {
            TextField("Nome do Negócio", text: $viewModel.businessName)
            TextField("Descrição", text: $viewModel.description)
            TextField("Telefone", text: $viewModel.phone)
                .keyboardType(.phonePad)
            TextField("Endereço", text: $viewModel.address)
        }
    }
}
