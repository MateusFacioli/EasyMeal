//
//  ScheduleSetupViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 11/02/26.
//

import SwiftUI
import Combine
import FirebaseAuth

class ScheduleSetupViewModel: ObservableObject {
    @Published var schedules: [Schedule] = []
    @Published var selectedDay = Calendar.current.component(.weekday, from: Date())
    @Published var startTime = Date()
    @Published var endTime = Date().addingTimeInterval(3600)
    @Published var selectedLocation: Location?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    var canAddSchedule: Bool {
        return selectedLocation != nil && endTime > startTime
    }
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.databaseService = databaseService
    }
    
    func loadSchedules() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        
        let path = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)/sellerProfile"
        
        databaseService.fetch(path: path)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure = completion {
                    self?.schedules = []
                }
            } receiveValue: { [weak self] (seller: Seller) in
                self?.schedules = seller.safeSchedules
            }
            .store(in: &cancellables)
    }
    
    func addSchedule() {
        guard let location = selectedLocation else {
            errorMessage = "Selecione uma localização"
            return
        }
        
        guard endTime > startTime else {
            errorMessage = "Horário final deve ser depois do inicial"
            return
        }
        
        let newSchedule = Schedule(
            id: UUID().uuidString,
            dayOfWeek: selectedDay,
            startTime: startTime,
            endTime: endTime,
            location: location,
            isActive: true
        )
        
        schedules.append(newSchedule)
        resetForm()
    }
    
    func deleteSchedule(at offsets: IndexSet) {
        schedules.remove(atOffsets: offsets)
    }
    
    func deleteSchedule(_ schedule: Schedule) {
        schedules.removeAll { $0.id == schedule.id }
    }
    
    func saveAllSchedules() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        
        let path = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)/sellerProfile"
        
        databaseService.update(path: path, data: ["schedules": schedulesAsDictionaries()])
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = "Erro ao salvar: \(error.localizedDescription)"
                } else {
                    print("✅ Horários salvos!")
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }
    
    func useCurrentLocationForNewSchedule() {
        LocationService().getCurrentLocation()
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] location in
                self?.selectedLocation = location
            }
            .store(in: &cancellables)
    }
    
    func resetForm() {
        selectedDay = Calendar.current.component(.weekday, from: Date())
        startTime = Date()
        endTime = Date().addingTimeInterval(3600)
        selectedLocation = nil
    }
    
    func dayName(for day: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.weekdaySymbols[day - 1].capitalized
    }
    
    private func schedulesAsDictionaries() -> [[String: Any]] {
        return schedules.map { schedule in
            [
                "id": schedule.id,
                "dayOfWeek": schedule.dayOfWeek,
                "startTime": schedule.startTime.timeIntervalSince1970,
                "endTime": schedule.endTime.timeIntervalSince1970,
                "isActive": schedule.isActive,
                "location": [
                    "latitude": schedule.location.latitude,
                    "longitude": schedule.location.longitude,
                    "address": schedule.location.address ?? "",
                    "placeName": schedule.location.placeName ?? ""
                ]
            ]
        }
    }
}
