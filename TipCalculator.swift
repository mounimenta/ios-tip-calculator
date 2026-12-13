//
//  TipCalculator.swift
//  TipCalculator (iOS)
//
//  Model layer. This file holds only the math, with no user interface code,
//  so the same logic can be read, tested, and compared with the Android
//  version (TipCalculator.kt) line by line.
//

import Foundation

/// Holds the results of one calculation.
struct TipResult {
    let tipAmount: Double      // Tip for the whole bill
    let totalAmount: Double    // Bill plus tip
    let perPerson: Double      // Total divided by number of people
}

enum TipCalculator {

    /// Tip percentages offered to the user.
    static let tipOptions: [Int] = [10, 15, 18, 20, 25]

    /// Calculates the tip, total, and amount per person.
    /// - Parameters:
    ///   - billText: The bill as typed by the user (may be empty or invalid).
    ///   - tipPercent: The selected tip percentage, for example 18.
    ///   - people: How many people share the bill (at least 1).
    /// - Returns: A TipResult. Invalid input is treated as a bill of 0.
    static func calculate(billText: String, tipPercent: Int, people: Int) -> TipResult {
        // Convert the text to a number. If it fails, use 0 so the app never crashes.
        let bill = Double(billText) ?? 0.0
        let safeBill = max(bill, 0.0)
        let safePeople = max(people, 1)

        let tip = safeBill * Double(tipPercent) / 100.0
        let total = safeBill + tip
        return TipResult(tipAmount: tip,
                         totalAmount: total,
                         perPerson: total / Double(safePeople))
    }
}
