//
//  ContentView.swift
//  TipCalculator (iOS)
//
//  View layer built with SwiftUI. The screen has:
//    1. A text field for the bill amount
//    2. A segmented picker for the tip percentage
//    3. A stepper for the number of people
//    4. A results section (tip, total, per person)
//    5. A Reset button
//
//  SwiftUI is declarative: when a @State value changes, the body is
//  redrawn automatically with the new results.
//

import SwiftUI

struct ContentView: View {

    // MARK: - State (values that change while the app runs)
    @State private var billText: String = ""
    @State private var tipPercent: Int = 18
    @State private var people: Int = 1
    @FocusState private var billFieldFocused: Bool   // Controls the keyboard

    // MARK: - Initializer
    /// Normally the app starts empty (bill "", 18% tip, 1 person).
    /// For automated testing, a script can pass DEMO_BILL, DEMO_TIP, and
    /// DEMO_PEOPLE environment variables when it launches the app in the
    /// iOS Simulator, so that screenshots of each feature can be captured.
    init() {
        let env = ProcessInfo.processInfo.environment
        _billText = State(initialValue: env["DEMO_BILL"] ?? "")
        _tipPercent = State(initialValue: Int(env["DEMO_TIP"] ?? "") ?? 18)
        _people = State(initialValue: Int(env["DEMO_PEOPLE"] ?? "") ?? 1)
    }

    // MARK: - Derived value
    /// Recalculated every time the view is redrawn.
    private var result: TipResult {
        TipCalculator.calculate(billText: billText, tipPercent: tipPercent, people: people)
    }

    // MARK: - Body
    var body: some View {
        NavigationStack {
            Form {
                // Section 1: Bill amount
                Section("Bill Amount") {
                    TextField("Enter bill (e.g. 48.50)", text: $billText)
                        .keyboardType(.decimalPad)        // Number keyboard on iPhone
                        .focused($billFieldFocused)
                        .accessibilityIdentifier("billField")
                }

                // Section 2: Tip percentage
                Section("Tip Percentage") {
                    Picker("Tip", selection: $tipPercent) {
                        ForEach(TipCalculator.tipOptions, id: \.self) { option in
                            Text("\(option)%").tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Section 3: Split between people
                Section("Split") {
                    Stepper("People: \(people)", value: $people, in: 1...20)
                }

                // Section 4: Results
                Section("Results") {
                    resultRow(label: "Tip", value: result.tipAmount)
                    resultRow(label: "Total", value: result.totalAmount)
                    resultRow(label: "Each Person Pays", value: result.perPerson, highlight: true)
                }

                // Section 5: Reset
                Section {
                    Button("Reset", role: .destructive, action: reset)
                        .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Tip Calculator")
            .toolbar {
                // "Done" button above the keyboard, because the decimal pad has no Return key.
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { billFieldFocused = false }
                }
            }
        }
    }

    // MARK: - Helpers

    /// Builds one row of the results section with the value shown as currency.
    private func resultRow(label: String, value: Double, highlight: Bool = false) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                .fontWeight(highlight ? .bold : .regular)
                .foregroundStyle(highlight ? Color.accentColor : Color.primary)
        }
    }

    /// Returns every input to its starting value.
    private func reset() {
        billText = ""
        tipPercent = 18
        people = 1
        billFieldFocused = false
    }
}

// MARK: - Preview (shown in the Xcode canvas, not in the running app)
#Preview {
    ContentView()
}
