//
//  AddScheduleSheetView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 04/07/26.
//

import SwiftUI
import FirebaseAuth
import Combine
import Foundation
import CoreLocation
import FirebaseDatabase

struct AddScheduleSheetView: View {
    @ObservedObject var viewModel: WeeklyScheduleViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showLocationPicker = false
    @State private var tempLocation: Location?
    
    var body: some View {
        NavigationView {
            Form {
                Section("Dia da Semana") {
                    Picker("Dia", selection: $viewModel.selectedDay) {
                        ForEach(viewModel.weekDays, id: \.number) { day in
                            Text(day.name).tag(day.number)
                        }
                    }
                    .pickerStyle(.wheel).frame(height: 120)
                }
                
                Section("Horário") {
                    DatePicker("Início", selection: $viewModel.startTime, displayedComponents: .hourAndMinute)
                    DatePicker("Fim", selection: $viewModel.endTime, displayedComponents: .hourAndMinute)
                }
                
                Section("Localização") {
                    Button(action: { showLocationPicker = true }) {
                        HStack {
                            Image(systemName: "mappin.circle.fill").foregroundColor(.red)
                            if let loc = viewModel.selectedLocation {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(loc.placeName ?? "Local selecionado")
                                        .font(.subheadline)
                                        .foregroundColor(.primary)
                                    if let addr = loc.address, !addr.isEmpty {
                                        Text(addr)
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                            .lineLimit(1)
                                    }
                                    Text("Lat: \(String(format: "%.4f", loc.latitude)), Lng: \(String(format: "%.4f", loc.longitude))")
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                }
                            } else {
                                Text("Selecionar localização")
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundColor(.gray)
                        }
                    }
                    
                    TextField("Apelido do local (ex: Praça Central)", text: $viewModel.locationName)
                        .font(.subheadline)
                }
                
                Section {
                    Button(action: {
                        viewModel.addSchedule()
                        dismiss()
                    }) {
                        HStack {
                            Spacer()
                            Label("Adicionar Horário", systemImage: "plus.circle.fill")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                    .disabled(viewModel.selectedLocation == nil)
                    .listRowBackground(viewModel.selectedLocation != nil ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                }
            }
            .navigationTitle("Novo Horário")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Cancelar") { dismiss() })
            .sheet(isPresented: $showLocationPicker, onDismiss: {
                // ✅ Quando a sheet fechar, verificar se há localização salva
                checkForSavedLocation()
            }) {
                LocationSetupView()
            }
        }
    }
    
    private func checkForSavedLocation() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let userPath = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)"
        let ref = Database.database().reference().child(userPath).child("currentLocation")
        
        ref.observeSingleEvent(of: .value) { snapshot in
            if snapshot.exists(),
               let dict = snapshot.value as? [String: Any],
               let lat = dict["latitude"] as? Double,
               let lng = dict["longitude"] as? Double {
                
                DispatchQueue.main.async {
                    viewModel.selectedLocation = Location(
                        latitude: lat,
                        longitude: lng,
                        address: dict["address"] as? String,
                        placeName: dict["placeName"] as? String
                    )
                    
                    if let placeName = dict["placeName"] as? String, !placeName.isEmpty {
                        viewModel.locationName = placeName
                    }
                    
                    print("✅ Localização capturada: \(lat), \(lng)")
                }
            }
        }
    }
}
