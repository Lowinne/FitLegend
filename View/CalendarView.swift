//
//  CalendarView.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//

import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query private var workouts: [WorkoutTemplate]
    @State private var selectedDate = Date()
    @State private var showCreateWorkout = false
    
    // Génère les 7 jours de la semaine actuelle
    let calendar = Calendar.current
    var weekDays: [Date] {
        let today = calendar.startOfDay(for: Date())
        let dayOfWeek = calendar.component(.weekday, from: today)
        let weekdays = calendar.range(of: .weekday, in: .weekOfYear, for: today)!
        let days = (weekdays.lowerBound ..< weekdays.upperBound).compactMap { day -> Date? in
            calendar.date(byAdding: .day, value: day - dayOfWeek, to: today)
        }
        return days
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [.black, .blue.opacity(0.2)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                
                VStack {
                    // Barre de la semaine
                    HStack(spacing: 12) {
                        ForEach(weekDays, id: \.self) { day in
                            VStack {
                                Text(day.format("EEE")) // Lun, Mar...
                                    .font(.caption2)
                                    .fontWeight(.semibold)
                                
                                Text(day.format("d")) // 1, 2...
                                    .font(.headline)
                            }
                            .foregroundStyle(calendar.isDate(day, inSameDayAs: selectedDate) ? .white : .white.opacity(0.5))
                            .frame(width: 45, height: 60)
                            .background(calendar.isDate(day, inSameDayAs: selectedDate) ? .blue.opacity(0.6) : .white.opacity(0.05))
                            .background(.ultraThinMaterial)
                            .cornerRadius(12)
                            .onTapGesture {
                                selectedDate = day
                            }
                        }
                    }
                    .padding()

                    // Liste des Workouts pour le jour sélectionné
                    ScrollView {
                        VStack(spacing: 15) {
                            // Bouton pour créer un nouveau programme
                            Button {
                                showCreateWorkout.toggle()
                            } label: {
                                Label("Créer un programme", systemImage: "plus.rectangle.on.rectangle")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(.white.opacity(0.1))
                                    .cornerRadius(12)
                            }
                            .padding(.horizontal)

                            // Liste des programmes existants (Simplifiée pour le MVP)
                            ForEach(workouts) { workout in
                                NavigationLink(destination: WorkoutRunnerView(workout: workout)) {
                                    VStack(alignment: .leading) {
                                        Text(workout.name)
                                            .font(.headline)
                                            .foregroundStyle(.white)
                                        Text("\(workout.exercises.count) exercices")
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.7))
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(.ultraThinMaterial)
                                    .cornerRadius(15)
                                    .padding(.horizontal)
                                }
                                .buttonStyle(.plain) // Pour garder notre design sans le bleu par défaut des liens
                            }
                        }
                    }
                    .sheet(isPresented: $showCreateWorkout) {
                        CreateWorkoutView()
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("Calendrier")
        }
    }
}

// Extension pour formater les dates facilement
extension Date {
    func format(_ format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: self)
    }
}
