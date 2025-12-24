//
//  Models.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//

import Foundation
import SwiftData

// 1. Le Modèle de l'Utilisateur (pour le côté RPG)
@Model
class User {
    var pseudo: String
    var profilePictureData: Data? // On stocke l'image sous forme de données binaires (Data)
    var level: Int
    var currentXP: Int
    var xpToNextLevel: Int // Combien d'XP il faut pour monter de niveau
    var joinDate: Date
    
    init(pseudo: String = "New Challenger") {
        self.pseudo = pseudo
        self.level = 1
        self.currentXP = 0
        self.xpToNextLevel = 1000 // Valeur arbitraire pour le niveau 1
        self.joinDate = Date()
    }
}

// 2. Le Modèle d'Exercice (La bibliothèque)
@Model
class Exercise {
    var id: UUID // Un identifiant unique universel
    var name: String
    var muscleGroup: String // Pectoraux, Dos, Jambes...
    var videoURL: String? // Optionnel : Lien YouTube
    var notes: String
    
    // Relation inverse : Un exercice peut appartenir à plusieurs programmes
    // (On le laisse vide pour l'instant, on y reviendra)
    
    init(name: String, muscleGroup: String, videoURL: String? = nil, notes: String = "") {
        self.id = UUID()
        self.name = name
        self.muscleGroup = muscleGroup
        self.videoURL = videoURL
        self.notes = notes
    }
}

// 3. Le Modèle de Workout (Le programme d'entraînement)
@Model
class WorkoutTemplate {
    var id: UUID
    var name: String
    var detail: String
    var themeColor: String // Pour faire joli dans l'UI (ex: "Red", "Blue")
    
    // Relation : Un Workout contient plusieurs Exercices
    // .cascade signifie : si je supprime le workout, je ne supprime PAS les exercices de la bibliothèque (heureusement !)
    @Relationship(deleteRule: .nullify)
    var exercises: [Exercise] = []
    var scheduledDate: Date?
    
    init(name: String, detail: String = "", themeColor: String = "Blue") {
        self.id = UUID()
        self.name = name
        self.detail = detail
        self.themeColor = themeColor
    }
}
