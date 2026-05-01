import SwiftUI

struct ContentView: View {
    @State private var secret: [Int] = []
    @State private var guessText: String = ""
    @State private var feedback: [(guess: String, exact: Int, partial: Int)] = []
    @State private var guessesUsed: Int = 0
    @State private var gameOver: Bool = false
    @State private var message: String = ""
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text("Codebreaker")
                .font(.largeTitle)
                .bold()
            
            Text("Guess the 3-digit code")
            
            TextField("Enter 3 digits", text: $guessText)
                .keyboardType(.numberPad)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
                .disabled(gameOver)
            
            Button(action: submitGuess) {
                Text("Submit Guess")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(gameOver ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding(.horizontal)
            .disabled(gameOver)
            
            List {
                ForEach(feedback.indices, id: \.self) { index in
                    let entry = feedback[index]
                    Text("\(entry.guess) → Exact: \(entry.exact), Partial: \(entry.partial)")
                }
            }
            
            if gameOver {
                Text(message)
                    .font(.title2)
                    .foregroundColor(.red)
                
                Button("Restart Game") {
                    restartGame()
                }
                .padding()
            }
            
            Spacer()
        }
        .onAppear {
            startGame()
        }
    }
    
    func startGame() {
        secret = generateSecret()
        feedback.removeAll()
        guessesUsed = 0
        gameOver = false
        message = ""
        guessText = ""
        
        print("Secret code: \(secret)")
    }
    
    func restartGame() {
        startGame()
    }
    
    func generateSecret() -> [Int] {
        return (0..<3).map { _ in Int.random(in: 0...9) }
    }
    
    func submitGuess() {
        guard guessText.count == 3,
              guessText.allSatisfy({ $0.isNumber }) else {
            return
        }
        
        let guess = guessText.compactMap { $0.wholeNumberValue }
        
        let result = evaluateGuess(secret: secret, guess: guess)
        
        feedback.append((guessText, result.exact, result.partial))
        guessesUsed += 1
        
        if result.exact == 3 {
            message = "You win in \(guessesUsed) guesses!"
            gameOver = true
        }
        
        else if guessesUsed == 8 {
            let secretString = secret.map(String.init).joined()
            message = "You lose! Code was \(secretString)"
            gameOver = true
        }
        
        guessText = ""
    }
    
    func evaluateGuess(secret: [Int], guess: [Int]) -> (exact: Int, partial: Int) {
        var exact = 0
        var secretUnused: [Int] = []
        var guessUnused: [Int] = []
        
        for i in 0..<3 {
            if guess[i] == secret[i] {
                exact += 1
            } else {
                secretUnused.append(secret[i])
                guessUnused.append(guess[i])
            }
        }
        
        var partial = 0
        var tempSecret = secretUnused
        
        for g in guessUnused {
            if let index = tempSecret.firstIndex(of: g) {
                partial += 1
                tempSecret.remove(at: index)
            }
        }
        
        return (exact, partial)
    }
}

#Preview {
    ContentView()
}
