import SwiftUI

struct ParentGateView: View {
    @Binding var unlocked: Bool
    @State private var a = Int.random(in: 3...9)
    @State private var b = Int.random(in: 2...8)
    @State private var answer = ""
    @State private var wrong = false

    var body: some View {
        VStack(spacing: 20) {
            Text("Parent Check").font(.title.bold())
            Text("What is \(a) + \(b)?").font(.title2)
            TextField("Answer", text: $answer)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .frame(width: 120)
            if wrong { Text("Try again").foregroundStyle(.red) }
            Button("Unlock") {
                if Int(answer) == a + b {
                    UserDefaults.standard.set(true, forKey: "parentUnlockedThisSession")
                    unlocked = true
                } else {
                    wrong = true
                    answer = ""
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
