//
//  DashboardView.swift.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//

import SwiftUI
import SwiftData
import PhotosUI // Essentiel pour le sélecteur

struct DashboardView: View {
    @Query private var users: [User]
    @Environment(\.modelContext) private var modelContext
    
    // État pour le sélecteur de photos
    @State private var selectedItem: PhotosPickerItem? = nil
    
    var user: User? { users.first }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [.black, .purple.opacity(0.3)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                
                VStack(spacing: 25) {
                    if let user = user {
                        // --- SECTION PROFIL AVEC SÉLECTEUR ---
                        VStack {
                            PhotosPicker(selection: $selectedItem, matching: .images) {
                                if let data = user.profilePictureData, let uiImage = UIImage(data: data) {
                                    // Affiche la photo choisie
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 120, height: 120)
                                        .clipShape(Circle())
                                } else {
                                    // Avatar par défaut si pas de photo
                                    Image(systemName: "person.circle.fill")
                                        .resizable()
                                        .frame(width: 120, height: 120)
                                        .foregroundStyle(.white.opacity(0.8))
                                        .background(.ultraThinMaterial)
                                        .clipShape(Circle())
                                }
                            }
                            .onChange(of: selectedItem) { _, _ in
                                loadImage() // Appelé quand on choisit une photo
                            }
                            
                            Text(user.pseudo)
                                .font(.title)
                                .bold()
                                .foregroundStyle(.white)
                            
                            Text("Niveau \(user.level)")
                                .font(.headline)
                                .foregroundStyle(.purple)
                        }
                        
                        // --- LE RESTE DU DASHBOARD (Barre XP, etc.) ---
                        // (Garde le code précédent ici : Barre d'XP et StatCards)
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("XP").font(.caption).bold().foregroundStyle(.white)
                                Spacer()
                                Text("\(user.currentXP) / \(user.xpToNextLevel)").font(.caption).foregroundStyle(.white.opacity(0.7))
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 10).fill(.white.opacity(0.1))
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
                                        .frame(width: geo.size.width * CGFloat(Double(user.currentXP) / Double(user.xpToNextLevel)))
                                }
                            }.frame(height: 12)
                        }
                        .padding().background(.ultraThinMaterial).cornerRadius(20).padding(.horizontal)
                        
                        HStack(spacing: 15) {
                            StatCard(title: "Force", value: "12", icon: "bolt.fill")
                            StatCard(title: "Endurance", value: "8", icon: "figure.run")
                        }.padding(.horizontal)
                        
                        Spacer()
                    } else {
                        Button("Créer mon compte de héros") {
                            modelContext.insert(User(pseudo: "Héros"))
                        }.buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Dashboard")
        }
    }
    
    // Fonction pour convertir la photo sélectionnée en Data pour SwiftData
    private func loadImage() {
        Task {
            if let data = try? await selectedItem?.loadTransferable(type: Data.self) {
                user?.profilePictureData = data
            }
        }
    }
}

// Cette vue doit être définie ici pour être utilisée plus haut
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack {
            Image(systemName: icon)
                .foregroundStyle(.purple)
            Text(value)
                .font(.title2).bold()
                .foregroundStyle(.white)
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.white.opacity(0.05))
        .background(.ultraThinMaterial)
        .cornerRadius(15)
    }
}
