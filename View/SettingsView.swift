//
//  SettingsView.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//


import SwiftUI
import FirebaseAuth

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteAlert = false
    
    var body: some View {
        List {
            Section("Compte") {
                Button("Se déconnecter") {
                    try? Auth.auth().signOut()
                    dismiss()
                }
                .foregroundStyle(.blue)
                
                Button("Supprimer mon compte", role: .destructive) {
                    showDeleteAlert = true
                }
            }
            
            Section("Administration") {
                NavigationLink("Gestion des exercices (Admin)") {
                    AdminExerciseListView()
                }
            }
        }
        .navigationTitle("Paramètres")
        .alert("Supprimer le compte ?", isPresented: $showDeleteAlert) {
            Button("Supprimer", role: .destructive) {
                // Logique Firebase pour supprimer l'utilisateur
                Auth.auth().currentUser?.delete()
            }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("Cette action est irréversible et supprimera toutes vos données de progression.")
        }
    }
}
