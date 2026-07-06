import SwiftUI

// MARK: - Animal model

struct Animal: Identifiable {
    let id = UUID()
    let name: String        // Display name, e.g. "Dog"
    let emoji: String       // Big emoji shown on card
    let soundFile: String   // Filename without extension, e.g. "dog"
    let soundLabel: String  // Fun label shown on tap, e.g. "Woof!"
    let topColor: Color     // Gradient start
    let bottomColor: Color  // Gradient end
}

// MARK: - Animal catalogue (20 animals)

extension Animal {
    static let all: [Animal] = [
        Animal(name: "Dog",      emoji: "🐶", soundFile: "dog",      soundLabel: "Woof!",
               topColor: Color(red: 1.0,  green: 0.80, blue: 0.30),
               bottomColor: Color(red: 0.95, green: 0.55, blue: 0.10)),

        Animal(name: "Cat",      emoji: "🐱", soundFile: "cat",      soundLabel: "Meow!",
               topColor: Color(red: 0.85, green: 0.70, blue: 1.0),
               bottomColor: Color(red: 0.60, green: 0.40, blue: 0.90)),

        Animal(name: "Cow",      emoji: "🐮", soundFile: "cow",      soundLabel: "Moo!",
               topColor: Color(red: 0.60, green: 0.85, blue: 0.50),
               bottomColor: Color(red: 0.25, green: 0.65, blue: 0.30)),

        Animal(name: "Lion",     emoji: "🦁", soundFile: "lion",     soundLabel: "Roar!",
               topColor: Color(red: 1.0,  green: 0.70, blue: 0.20),
               bottomColor: Color(red: 0.85, green: 0.40, blue: 0.05)),

        Animal(name: "Elephant", emoji: "🐘", soundFile: "elephant", soundLabel: "Trumpet!",
               topColor: Color(red: 0.70, green: 0.80, blue: 0.95),
               bottomColor: Color(red: 0.40, green: 0.55, blue: 0.80)),

        Animal(name: "Duck",     emoji: "🐥", soundFile: "duck",     soundLabel: "Quack!",
               topColor: Color(red: 1.0,  green: 0.95, blue: 0.30),
               bottomColor: Color(red: 0.90, green: 0.75, blue: 0.05)),

        Animal(name: "Frog",     emoji: "🐸", soundFile: "frog",     soundLabel: "Ribbit!",
               topColor: Color(red: 0.40, green: 0.90, blue: 0.50),
               bottomColor: Color(red: 0.10, green: 0.65, blue: 0.25)),

        Animal(name: "Horse",    emoji: "🐴", soundFile: "horse",    soundLabel: "Neigh!",
               topColor: Color(red: 0.90, green: 0.65, blue: 0.45),
               bottomColor: Color(red: 0.65, green: 0.38, blue: 0.18)),

        Animal(name: "Pig",      emoji: "🐷", soundFile: "pig",      soundLabel: "Oink!",
               topColor: Color(red: 1.0,  green: 0.75, blue: 0.80),
               bottomColor: Color(red: 0.95, green: 0.45, blue: 0.60)),

        Animal(name: "Sheep",    emoji: "🐑", soundFile: "sheep",    soundLabel: "Baa!",
               topColor: Color(red: 0.90, green: 0.95, blue: 1.0),
               bottomColor: Color(red: 0.60, green: 0.70, blue: 0.90)),

        Animal(name: "Monkey",   emoji: "🐵", soundFile: "monkey",   soundLabel: "Ooh Ooh!",
               topColor: Color(red: 0.95, green: 0.75, blue: 0.40),
               bottomColor: Color(red: 0.75, green: 0.48, blue: 0.12)),

        Animal(name: "Chicken",  emoji: "🐔", soundFile: "chicken",  soundLabel: "Cluck!",
               topColor: Color(red: 1.0,  green: 0.88, blue: 0.40),
               bottomColor: Color(red: 0.95, green: 0.60, blue: 0.10)),

        Animal(name: "Bear",     emoji: "🐻", soundFile: "bear",     soundLabel: "Growl!",
               topColor: Color(red: 0.75, green: 0.58, blue: 0.42),
               bottomColor: Color(red: 0.48, green: 0.33, blue: 0.18)),

        Animal(name: "Owl",      emoji: "🦉", soundFile: "owl",      soundLabel: "Hoo!",
               topColor: Color(red: 0.45, green: 0.40, blue: 0.75),
               bottomColor: Color(red: 0.25, green: 0.19, blue: 0.55)),

        Animal(name: "Bee",      emoji: "🐝", soundFile: "bee",      soundLabel: "Buzz!",
               topColor: Color(red: 1.0,  green: 0.90, blue: 0.10),
               bottomColor: Color(red: 0.85, green: 0.60, blue: 0.00)),

        Animal(name: "Snake",    emoji: "🐍", soundFile: "snake",    soundLabel: "Hiss!",
               topColor: Color(red: 0.30, green: 0.75, blue: 0.40),
               bottomColor: Color(red: 0.10, green: 0.50, blue: 0.20)),

        Animal(name: "Tiger",    emoji: "🐯", soundFile: "tiger",    soundLabel: "Grr!",
               topColor: Color(red: 1.0,  green: 0.60, blue: 0.10),
               bottomColor: Color(red: 0.80, green: 0.30, blue: 0.00)),

        Animal(name: "Penguin",  emoji: "🐧", soundFile: "penguin",  soundLabel: "Squawk!",
               topColor: Color(red: 0.30, green: 0.60, blue: 0.90),
               bottomColor: Color(red: 0.10, green: 0.30, blue: 0.65)),

        Animal(name: "Rabbit",   emoji: "🐰", soundFile: "rabbit",   soundLabel: "Squeak!",
               topColor: Color(red: 1.0,  green: 0.80, blue: 0.90),
               bottomColor: Color(red: 0.90, green: 0.50, blue: 0.70)),

        Animal(name: "Fish",     emoji: "🐠", soundFile: "fish",     soundLabel: "Blub!",
               topColor: Color(red: 0.10, green: 0.75, blue: 0.95),
               bottomColor: Color(red: 0.00, green: 0.45, blue: 0.80)),
    ]
}
