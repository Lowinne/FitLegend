//
//  HealthManager.swift
//  FitLegend
//
//  Created by Boris Prince on 24/12/2025.
//


import HealthKit

class HealthManager {
    let healthStore = HKHealthStore()
    
    func requestAuthorization() {
        // On veut enregistrer des entraînements (Workouts)
        let typesToShare: Set = [HKQuantityType.workoutType()]
        
        healthStore.requestAuthorization(toShare: typesToShare, read: nil) { success, error in
            if !success {
                print("Erreur d'autorisation HealthKit: \(String(describing: error))")
            }
        }
    }
}
