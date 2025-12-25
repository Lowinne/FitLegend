//
//  HealthManager.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//


import Foundation
import HealthKit

class HealthManager {
    // Singleton : une seule instance partagée pour toute l'app
    static let shared = HealthManager()
    
    let healthStore = HKHealthStore()
    
    // 1. Demander la permission (déjà vu)
    func requestAuthorization() {
        let typesToShare: Set = [
            HKObjectType.workoutType(),
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!
        ]
        let typesToRead: Set = [
            HKObjectType.workoutType()
        ]
        
        healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead) { success, error in
            if !success {
                print("Erreur Auth HealthKit: \(String(describing: error))")
            }
        }
    }
    
    // 2. Sauvegarder la séance
    func saveWorkout(startTime: Date, endTime: Date, calories: Double) {
        // Configuration de la séance (Musculation Fonctionnelle)
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .functionalStrengthTraining
        configuration.locationType = .indoor

        let builder = HKWorkoutBuilder(healthStore: healthStore, configuration: configuration, device: .local())
        
        builder.beginCollection(withStart: startTime) { (success, error) in
            guard success else { return }
            
            // Création de l'échantillon de calories
            let type = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
            let quantity = HKQuantity(unit: .kilocalorie(), doubleValue: calories)
            let sample = HKQuantitySample(type: type, quantity: quantity, start: startTime, end: endTime)
            
            // Ajout des calories à la séance
            builder.add([sample]) { (success, error) in
                guard success else { return }
                
                // Fin de la collecte et sauvegarde
                builder.endCollection(withEnd: endTime) { (success, error) in
                    guard success else { return }
                    
                    builder.finishWorkout { (workout, error) in
                        if success {
                            print("✅ Séance sauvegardée dans Apple Santé !")
                        } else {
                            print("❌ Erreur de sauvegarde: \(String(describing: error))")
                        }
                    }
                }
            }
        }
    }
}
