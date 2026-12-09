//
//  WeeklyScheduleView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 04/07/26.
//

import SwiftUI

struct WeeklyScheduleView: View {
    @StateObject private var viewModel = WeeklyScheduleViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showMap = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Carregando agenda...").scaleEffect(1.2)
                    Spacer()
                } else if viewModel.schedules.isEmpty {
                    ScheduleEmptyState {
                        viewModel.showAddSheet = true
                    }
                } else {
                    ScheduleList(viewModel: viewModel)
                }
            }
            .navigationTitle("Agenda Semanal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fechar", action: dismiss.callAsFunction)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            showMap = true
                        } label: {
                            Image(systemName: AppIcons.Location.route)
                                .foregroundColor(AppColors.Accent.primary)
                        }

                        Button {
                            viewModel.showAddSheet = true
                        } label: {
                            Image(systemName: AppIcons.Misc.add)
                                .font(.title3).foregroundColor(AppColors.Accent.primary)
                        }
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                AddScheduleSheetView(viewModel: viewModel)
            }
            .sheet(isPresented: $showMap) {
                ScheduleMapView(viewModel: viewModel) {
                    showMap = false
                }
            }
            .onAppear {
                viewModel.loadSchedules()
            }
        }
    }
}

#Preview {
    WeeklyScheduleView()
}
