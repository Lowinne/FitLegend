//
//  ContentView.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    
    // 1. La "Requête" magique qui récupère tous les exercices triés par nom
    @Query(sort: \Exercise.name) private var exercises: [Exercise]
    
    @State private var showAddExercise = false
    
    var body: some View {
        TabView {
            
            NavigationStack {
                ZStack {
                    // Fond dégradé
                    LinearGradient(colors: [Color.black, Color.blue.opacity(0.4)],
                                   startPoint: .top,
                                   endPoint: .bottom)
                        .ignoresSafeArea()
                    
                    List {
                        if exercises.isEmpty {
                            // Message si vide
                            ContentUnavailableView("Aucun exercice",
                                                 systemImage: "dumbbell",
                                                 description: Text("Clique sur le + pour commencer"))
                                .listRowBackground(Color.clear)
                        } else {
                            ForEach(exercises) { exercise in
                                ExerciseCard(exercise: exercise)
                                    .listRowSeparator(.hidden) // Cache les lignes de séparation moches
                                    .listRowBackground(Color.clear) // Rend le fond de ligne transparent
                            }
                            .onDelete(perform: deleteExercise) // Active la suppression
                        }
                    }
                    .listStyle(.plain) // Enlève le style par défaut des listes iOS
                    .scrollContentBackground(.hidden) // Rend la liste transparente pour voir ton dégradé
                }
                .navigationTitle("Ma Bibliothèque")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showAddExercise.toggle()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                        }
                    }
                }
                .sheet(isPresented: $showAddExercise) {
                    AddExerciseView()
                }
                .onAppear {
                    // Demande l'accès à Santé dès que l'utilisateur arrive sur l'accueil
                    HealthManager.shared.requestAuthorization()
                }
            }.tabItem {
                Label("Exercices", systemImage: "dumbbell")
            }
            
            DashboardView()
                .tabItem {
                    Label("Profil", systemImage: "person.fill")
                }
            
            CalendarView()
                .tabItem {
                    Label("Calendrier", systemImage: "calendar")
                }
            
        }.tint(.blue)
    }
    
    // Fonction pour supprimer un exercice
    private func deleteExercise(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(exercises[index])
        }
    }
}

// 4. Sous-vue pour le design de la "Carte" d'exercice (Glassmorphism)
struct ExerciseCard: View {
    let exercise: Exercise
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(exercise.name)
                    .font(.headline)
                    .foregroundStyle(.white)
                
                Text(exercise.muscleGroup)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
            }
            
            Spacer()
            
            if let url = exercise.videoURL, !url.isEmpty {
                Image(systemName: "play.rectangle.fill")
                    .foregroundStyle(.red)
            }
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding()
        .background(.white.opacity(0.1)) // Effet de verre
        .background(.ultraThinMaterial)  // Flou iOS
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(.white.opacity(0.2), lineWidth: 1) // Bordure fine pour l'effet premium
        )
    }
}
