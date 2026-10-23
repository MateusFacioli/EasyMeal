//
//  WeeklyScheduleViewModel.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 04/07/26.
//

import SwiftUI
import Combine
import FirebaseAuth

class WeeklyScheduleViewModel: ObservableObject {
    @Published var schedules: [Schedule] = []
    @Published var isLoading = false
    @Published var showAddSheet = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    
    // Para adicionar/editar
    @Published var selectedDay: Int = Calendar.current.component(.weekday, from: Date())
    @Published var startTime = Date()
    @Published var endTime = Date().addingTimeInterval(3600)
    @Published var selectedLocation: Location?
    @Published var locationName = ""
    
    var groupedSchedules: [(dayName: String, dayNumber: Int, schedules: [Schedule])] {
        let grouped = Dictionary(grouping: schedules) { $0.dayOfWeek }
        
        return [1, 2, 3, 4, 5, 6, 7].compactMap { day in
            guard let daySchedules = grouped[day] else { return nil }
            return (dayName: dayName(for: day), dayNumber: day, schedules: daySchedules.sorted { $0.startTime < $1.startTime })
        }
    }
    
    var allMapAnnotations: [MapAnnotationItem] {
        schedules.compactMap { schedule in
            MapAnnotationItem(
                id: schedule.id,
                title: "\(dayName(for: schedule.dayOfWeek)) \(timeString(for: schedule.startTime))",
                coordinate: schedule.location.coordinate
            )
        }
    }
    
    private let databaseService: DatabaseServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(databaseService: DatabaseServiceProtocol = DatabaseService()) {
        self.databaseService = databaseService
        // ✅ Observar quando uma localização for salva
        NotificationCenter.default
            .publisher(for: NSNotification.Name("LocationSaved"))
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                       //MARK: fix A localização foi salva, mas precisamos capturá-la
                print("📍 LocationSaved notification received")
            }
            .store(in: &cancellables)
    }
    
    func loadSchedules() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        let path = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)/sellerProfile"
        
        databaseService.fetch(path: path)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    print("❌ Erro ao carregar horários: \(error)")
                }
            } receiveValue: { [weak self] (seller: Seller) in
                self?.schedules = seller.safeSchedules
            }
            .store(in: &cancellables)
    }
    
    func addSchedule() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        guard let location = selectedLocation else {
            errorMessage = "Selecione uma localização"
            return
        }
        
        guard endTime > startTime else {
            errorMessage = "Horário final deve ser depois do inicial"
            return
        }
        
        var finalLocation = location
        if !locationName.isEmpty {
            finalLocation.placeName = locationName
        }
        
        let newSchedule = Schedule(
            id: UUID().uuidString,
            dayOfWeek: selectedDay,
            startTime: startTime,
            endTime: endTime,
            location: finalLocation,
            isActive: true
        )
        
        schedules.append(newSchedule)
        saveToFirebase()
        resetForm()
        showAddSheet = false
        successMessage = "Horário adicionado!"
    }
    
    func removeSchedule(_ schedule: Schedule) {
        schedules.removeAll { $0.id == schedule.id }
        saveToFirebase()
    }
    
    private func saveToFirebase() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let path = "\(Constants.FirebasePaths.users)/\(Constants.FirebasePaths.sellers)/\(userId)/sellerProfile"
        
        databaseService.update(path: path, data: ["schedules": schedulesAsDictionaries()])
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.errorMessage = "Erro ao salvar: \(error.localizedDescription)"
                } else {
                    print("✅ Agenda salva no Firebase!")
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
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
    
    func resetForm() {
        selectedDay = Calendar.current.component(.weekday, from: Date())
        startTime = Date()
        endTime = Date().addingTimeInterval(3600)
        selectedLocation = nil
        locationName = ""
    }
    
    // MARK: - Helpers
    func dayName(for day: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.weekdaySymbols[day - 1].capitalized
    }
    
    func timeString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    var weekDays: [(name: String, number: Int)] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.weekdaySymbols.enumerated().map { ($0.element.capitalized, $0.offset + 1) }
    }
}
