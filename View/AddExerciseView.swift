//
//  AddExerciseView.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//

import SwiftUI
import SwiftData

struct AddExerciseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    // Champs du formulaire
    @State private var name = ""
    @State private var muscleGroup = "Pectoraux"
    @State private var videoURL = ""
    
    let muscleGroups = ["Pectoraux", "Dos", "Jambes", "Épaules", "Bras", "Abdos"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fond translucide
                Color.clear.background(.ultraThinMaterial)
                    .ignoresSafeArea()
                
                Form {
                    Section("Détails de l'exercice") {
                        TextField("Nom (ex: Développé Couché)", text: $name)
                        
                        Picker("Groupe Musculaire", selection: $muscleGroup) {
                            ForEach(muscleGroups, id: \.self) { group in
                                Text(group)
                            }
                        }
                    }
                    
                    Section("Lien Vidéo (YouTube)") {
                        TextField("https://youtube.com/...", text: $videoURL)
                            .keyboardType(.URL)
                            .autocorrectionDisabled()
                    }
                    
                    Button("Enregistrer l'exercice") {
                        saveExercise()
                    }
                    .frame(maxWidth: .infinity)
                    .disabled(name.isEmpty)
                }
                .scrollContentBackground(.hidden) // Cache le fond gris standard du Form
            }
            .navigationTitle("Nouvel Exercice")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
            }
        }
    }
    
    private func saveExercise() {
        let newExercise = Exercise(
            name: name,
            muscleGroup: muscleGroup,
            videoURL: videoURL.isEmpty ? nil : videoURL
        )
        modelContext.insert(newExercise)
        dismiss() // Ferme la fenêtre
    }
}
