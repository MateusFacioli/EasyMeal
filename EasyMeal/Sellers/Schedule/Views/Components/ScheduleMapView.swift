//
//  ScheduleMapView.swift
//  EasyMeal
//
//  Created by Mateus Rodrigues on 08/12/26.
//

import SwiftUI
import MapKit

struct ScheduleMapView: View {
    @ObservedObject var viewModel: WeeklyScheduleViewModel
    let onClose: () -> Void

    private var mapRegion: MKCoordinateRegion {
        guard let first = viewModel.allMapAnnotations.first else {
            return MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: -23.5505, longitude: -46.6333),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            )
        }

        return MKCoordinateRegion(
            center: first.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    }

    var body: some View {
        NavigationView {
            Group {
                if viewModel.allMapAnnotations.isEmpty {
                    Text("Nenhuma localização cadastrada")
                        .foregroundColor(AppColors.Accent.disabled)
                } else {
                    Map(
                        coordinateRegion: .constant(mapRegion),
                        annotationItems: viewModel.allMapAnnotations
                    ) { item in
                        MapAnnotation(coordinate: item.coordinate) {
                            VStack(spacing: 2) {
                                Image(systemName: AppIcons.Location.pin)
                                    .font(.title2)
                                    .foregroundColor(AppColors.Accent.tertiary)

                                Text(item.title ?? "")
                                    .font(.caption2)
                                    .padding(4)
                                    .background(AppColors.Accent.white)
                                    .cornerRadius(10)
                                    .shadow(radius: 1)
                            }
                        }
                    }
                    .cornerRadius(10)
                    .padding()
                }
            }
            .navigationTitle("Mapa da Semana")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar", action: onClose)
                }
            }
        }
    }
}
