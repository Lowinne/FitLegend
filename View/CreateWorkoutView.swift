//
//  CreateWorkoutView.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//


import SwiftUI
import SwiftData

struct CreateWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    // On récupère la liste des exercices disponibles pour les proposer
    @Query(sort: \Exercise.name) private var availableExercises: [Exercise]
    
    @State private var name = ""
    @State private var selectedExercises = Set<Exercise>() // Utilise un Set pour éviter les doublons
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.clear.background(.ultraThinMaterial).ignoresSafeArea()
                
                Form {
                    Section("Nom de la séance") {
                        TextField("ex: Full Body Express", text: $name)
                    }
                    
                    Section("Choisir les exercices") {
                        if availableExercises.isEmpty {
                            Text("Crée d'abord des exercices dans l'onglet Bibliothèque.")
                                .font(.caption).foregroundStyle(.secondary)
                        } else {
                            ForEach(availableExercises) { exercise in
                                HStack {
                                    Text(exercise.name)
                                    Spacer()
                                    if selectedExercises.contains(exercise) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(.blue)
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    if selectedExercises.contains(exercise) {
                                        selectedExercises.remove(exercise)
                                    } else {
                                        selectedExercises.insert(exercise)
                                    }
                                }
                            }
                        }
                    }
                    
                    Button("Enregistrer le programme") {
                        saveWorkout()
                    }
                    .frame(maxWidth: .infinity)
                    .disabled(name.isEmpty || selectedExercises.isEmpty)
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Nouveau Programme")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
            }
        }
    }
    
    private func saveWorkout() {
        let newWorkout = WorkoutTemplate(name: name)
        newWorkout.exercises = Array(selectedExercises)
        modelContext.insert(newWorkout)
        dismiss()
    }
}
