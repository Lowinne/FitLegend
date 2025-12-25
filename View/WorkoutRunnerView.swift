//
//  WorkoutRunnerView.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//


import SwiftUI
import SwiftData
internal import Combine

struct WorkoutRunnerView: View {
    let workout: WorkoutTemplate
    @Environment(\.dismiss) private var dismiss
    
    // États du chrono
    @State private var timeElapsed = 0
    @State private var timerActive = true
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    // État de progression
    @State private var currentExerciseIndex = 0
    
    @Query private var users: [User]
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        ZStack {
            // Fond sombre et immersif
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 30) {
                // 1. Header avec Chrono
                HStack {
                    Button("Abandonner") { dismiss() }
                        .foregroundStyle(.red)
                    Spacer()
                    Text(formatTime(timeElapsed))
                        .font(.system(.title, design: .monospaced))
                        .bold()
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(.white.opacity(0.1))
                        .cornerRadius(20)
                    Spacer()
                    Button(timerActive ? "Pause" : "Reprendre") {
                        timerActive.toggle()
                    }
                }
                .padding()

                // 2. Exercice Actuel
                VStack(spacing: 20) {
                    Text("EXERCICE \(currentExerciseIndex + 1) / \(workout.exercises.count)")
                        .font(.caption)
                        .tracking(2)
                        .foregroundStyle(.blue)

                    Text(workout.exercises[currentExerciseIndex].name)
                        .font(.system(size: 40, weight: .bold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                    
                    if let muscle = workout.exercises[currentExerciseIndex].muscleGroup as String? {
                         Text(muscle)
                            .padding(.horizontal, 15)
                            .padding(.vertical, 5)
                            .background(.blue.opacity(0.2))
                            .cornerRadius(10)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(.ultraThinMaterial)
                .cornerRadius(30)
                .padding()

                Spacer()

                // 3. Contrôles de navigation
                HStack(spacing: 40) {
                    if currentExerciseIndex < workout.exercises.count - 1 {
                        Button(action: { currentExerciseIndex += 1 }) {
                            Text("Exercice Suivant")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.blue)
                                .foregroundStyle(.white)
                                .cornerRadius(15)
                        }
                    } else {
                        Button(action: finishWorkout) {
                            Text("Terminer la Séance")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.green)
                                .foregroundStyle(.white)
                                .cornerRadius(15)
                        }
                    }
                }
                .padding()
            }
        }
        .onReceive(timer) { _ in
            if timerActive {
                timeElapsed += 1
            }
        }
    }
    
    // Formate les secondes en 00:00
    func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
    
    func finishWorkout() {
        guard let currentUser = users.first else { return }
        
        // 1. Calculs des données
        // Estimation simple : 6 calories par minute pour de la muscu (moyenne standard)
        let durationInMinutes = Double(timeElapsed) / 60.0
        let caloriesBurned = durationInMinutes * 6.0
        
        let startDate = Date().addingTimeInterval(-Double(timeElapsed)) // Il y a X minutes
        let endDate = Date()
        
        // 2. Sauvegarde dans Apple Santé
        HealthManager.shared.saveWorkout(startTime: startDate, endTime: endDate, calories: caloriesBurned)
        
        // 3. Logique de jeu (XP) - Ton code existant
        let xpGained = (workout.exercises.count * 100) + (timeElapsed / 60 * 10)
        currentUser.currentXP += xpGained
        
        if currentUser.currentXP >= currentUser.xpToNextLevel {
            currentUser.level += 1
            currentUser.currentXP -= currentUser.xpToNextLevel
            currentUser.xpToNextLevel = Int(Double(currentUser.xpToNextLevel) * 1.2)
        }
        
        // 4. Sauvegarde locale et fermeture
        try? modelContext.save()
        dismiss()
    }
}
