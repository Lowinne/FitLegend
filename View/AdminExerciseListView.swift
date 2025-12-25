//
//  AdminExerciseListView.swift
//  FitLegend
//
//  Created by Boris Prince on 25/12/2025.
//


import SwiftUI
import SwiftData

struct AdminExerciseListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Exercise.name) private var allExercises: [Exercise]
    
    var body: some View {
        ZStack {
            // Fond sombre spécial Admin
            LinearGradient(colors: [.black, .red.opacity(0.15)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            
            List {
                ForEach(allExercises) { exercise in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(exercise.name)
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text(exercise.muscleGroup)
                                .font(.caption)
                                .foregroundStyle(.gray)
                        }
                        Spacer()
                        
                        // Indicateur si une vidéo est présente
                        if exercise.videoURL != nil {
                            Image(systemName: "video.fill")
                                .foregroundStyle(.blue)
                                .font(.caption)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.05))
                }
                .onDelete(perform: deleteItems)
            }
            .navigationTitle("Gestion Admin")
            .scrollContentBackground(.hidden)
            .toolbar {
                EditButton() // Bouton natif pour supprimer en masse
            }
        }
    }
    
    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(allExercises[index])
            }
            try? modelContext.save()
        }
    }
}
