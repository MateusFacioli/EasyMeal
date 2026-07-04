//
//  WeeklyScheduleView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 04/07/26.
//

import SwiftUI
import MapKit

struct WeeklyScheduleView: View {
    @StateObject private var viewModel = WeeklyScheduleViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var showMap = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Carregando agenda...").scaleEffect(1.2)
                    Spacer()
                } else if viewModel.schedules.isEmpty {
                    emptyStateView
                } else {
                    scheduleContentView
                }
            }
            .navigationTitle("Agenda Semanal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fechar") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button(action: { showMap = true }) {
                            Image(systemName: "map.fill").foregroundColor(.blue)
                        }
                        Button(action: { viewModel.showAddSheet = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3).foregroundColor(.blue)
                        }
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                AddScheduleSheetView(viewModel: viewModel)
            }
            .sheet(isPresented: $showMap) {
                scheduleMapView
            }
            .onAppear { viewModel.loadSchedules() }
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 60)).foregroundColor(.gray.opacity(0.5))
            Text("Nenhum horário cadastrado")
                .font(.title3).fontWeight(.medium)
            Text("Adicione seus horários de atendimento\npara que os clientes saibam onde encontrar você")
                .font(.subheadline).foregroundColor(.gray)
                .multilineTextAlignment(.center).padding(.horizontal, 40)
            Button(action: { viewModel.showAddSheet = true }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Adicionar Horário")
                }
                .fontWeight(.medium).padding(.horizontal, 30).padding(.vertical, 12)
                .background(Color.blue).foregroundColor(.white).cornerRadius(10)
            }
            Spacer()
        }
    }
    
    // MARK: - Schedule Content
    private var scheduleContentView: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(viewModel.groupedSchedules, id: \.dayNumber) { group in
                    DayScheduleCard(
                        dayName: group.dayName,
                        schedules: group.schedules,
                        onDelete: { schedule in viewModel.removeSchedule(schedule) }
                    )
                }
            }
            .padding()
        }
    }
    
    // MARK: - Map View
    private var scheduleMapView: some View {
        NavigationView {
            VStack {
                if viewModel.allMapAnnotations.isEmpty {
                    Text("Nenhuma localização cadastrada")
                        .foregroundColor(.gray)
                } else {
                    Map(coordinateRegion: .constant(mapRegion), annotationItems: viewModel.allMapAnnotations) { item in
                        MapAnnotation(coordinate: item.coordinate) {
                            VStack(spacing: 2) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.title2).foregroundColor(.orange)
                                Text(item.title ?? "")
                                    .font(.caption2).padding(4)
                                    .background(.white).cornerRadius(4)
                                    .shadow(radius: 1)
                            }
                        }
                    }
                    .cornerRadius(12).padding()
                }
            }
            .navigationTitle("Mapa da Semana")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Fechar") { showMap = false })
        }
    }
    
    private var mapRegion: MKCoordinateRegion {
        guard let first = viewModel.allMapAnnotations.first else {
            return MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: -23.5505, longitude: -46.6333),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            )
        }
        return MKCoordinateRegion(center: first.coordinate, span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05))
    }
}

#Preview {
    WeeklyScheduleView()
}
