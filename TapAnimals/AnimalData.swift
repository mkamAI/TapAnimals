import SwiftUI

// MARK: - Animal model

struct Animal: Identifiable {
    let id = UUID()
    let name: String        // Display name, e.g. "Dog"
    let emoji: String       // Big emoji shown on card
    let soundFile: String   // Filename without extension, e.g. "dog"
    let soundLabel: String  // Fun label shown on tap, e.g. "Woof!"
    let fact: String        // Fun fact shown after sound (premium)
    let topColor: Color     // Gradient start
    let bottomColor: Color  // Gradient end
}

// MARK: - Animal catalogue (20 animals)

extension Animal {
    static let all: [Animal] = [
        Animal(name: "Dog",      emoji: "🐶", soundFile: "dog",      soundLabel: "Woof!",
               fact: "Dogs can sniff out smells 1,000 times better than you!",
               topColor: Color(red: 1.0,  green: 0.80, blue: 0.30),
               bottomColor: Color(red: 0.95, green: 0.55, blue: 0.10)),

        Animal(name: "Cat",      emoji: "🐱", soundFile: "cat",      soundLabel: "Meow!",
               fact: "Cats spend more than half their life just napping!",
               topColor: Color(red: 0.85, green: 0.70, blue: 1.0),
               bottomColor: Color(red: 0.60, green: 0.40, blue: 0.90)),

        Animal(name: "Cow",      emoji: "🐮", soundFile: "cow",      soundLabel: "Moo!",
               fact: "Cows have best friends — and get really sad when apart!",
               topColor: Color(red: 0.60, green: 0.85, blue: 0.50),
               bottomColor: Color(red: 0.25, green: 0.65, blue: 0.30)),

        Animal(name: "Lion",     emoji: "🦁", soundFile: "lion",     soundLabel: "Roar!",
               fact: "A lion's roar is SO loud you can hear it 5 miles away!",
               topColor: Color(red: 1.0,  green: 0.70, blue: 0.20),
               bottomColor: Color(red: 0.85, green: 0.40, blue: 0.05)),

        Animal(name: "Elephant", emoji: "🐘", soundFile: "elephant", soundLabel: "Trumpet!",
               fact: "Elephants can't jump — not even a tiny bit!",
               topColor: Color(red: 0.70, green: 0.80, blue: 0.95),
               bottomColor: Color(red: 0.40, green: 0.55, blue: 0.80)),

        Animal(name: "Duck",     emoji: "🐥", soundFile: "duck",     soundLabel: "Quack!",
               fact: "Ducks sleep with one eye open to keep watch — sneaky!",
               topColor: Color(red: 1.0,  green: 0.95, blue: 0.30),
               bottomColor: Color(red: 0.90, green: 0.75, blue: 0.05)),

        Animal(name: "Frog",     emoji: "🐸", soundFile: "frog",     soundLabel: "Ribbit!",
               fact: "Frogs drink through their skin — no gulping needed!",
               topColor: Color(red: 0.40, green: 0.90, blue: 0.50),
               bottomColor: Color(red: 0.10, green: 0.65, blue: 0.25)),

        Animal(name: "Horse",    emoji: "🐴", soundFile: "horse",    soundLabel: "Neigh!",
               fact: "Horses can snooze standing up — no bed needed!",
               topColor: Color(red: 0.90, green: 0.65, blue: 0.45),
               bottomColor: Color(red: 0.65, green: 0.38, blue: 0.18)),

        Animal(name: "Pig",      emoji: "🐷", soundFile: "pig",      soundLabel: "Oink!",
               fact: "Pigs are super smart — smarter than most dogs!",
               topColor: Color(red: 1.0,  green: 0.75, blue: 0.80),
               bottomColor: Color(red: 0.95, green: 0.45, blue: 0.60)),

        Animal(name: "Sheep",    emoji: "🐑", soundFile: "sheep",    soundLabel: "Baa!",
               fact: "Sheep remember 50 friends by face — can you?",
               topColor: Color(red: 0.90, green: 0.95, blue: 1.0),
               bottomColor: Color(red: 0.60, green: 0.70, blue: 0.90)),

        Animal(name: "Monkey",   emoji: "🐵", soundFile: "monkey",   soundLabel: "Ooh Ooh!",
               fact: "Monkeys peel bananas from the bottom — try it yourself!",
               topColor: Color(red: 0.95, green: 0.75, blue: 0.40),
               bottomColor: Color(red: 0.75, green: 0.48, blue: 0.12)),

        Animal(name: "Chicken",  emoji: "🐔", soundFile: "chicken",  soundLabel: "Cluck!",
               fact: "Chickens remember over 100 different faces — even yours!",
               topColor: Color(red: 1.0,  green: 0.88, blue: 0.40),
               bottomColor: Color(red: 0.95, green: 0.60, blue: 0.10)),

        Animal(name: "Bear",     emoji: "🐻", soundFile: "bear",     soundLabel: "Growl!",
               fact: "Bears can sprint faster than a racehorse — run!",
               topColor: Color(red: 0.75, green: 0.58, blue: 0.42),
               bottomColor: Color(red: 0.48, green: 0.33, blue: 0.18)),

        Animal(name: "Owl",      emoji: "🦉", soundFile: "owl",      soundLabel: "Hoo!",
               fact: "Owls spin their heads almost all the way around — whoa!",
               topColor: Color(red: 0.45, green: 0.40, blue: 0.75),
               bottomColor: Color(red: 0.25, green: 0.19, blue: 0.55)),

        Animal(name: "Bee",      emoji: "🐝", soundFile: "bee",      soundLabel: "Buzz!",
               fact: "Bees visit thousands of flowers just to fill one jar of honey!",
               topColor: Color(red: 1.0,  green: 0.90, blue: 0.10),
               bottomColor: Color(red: 0.85, green: 0.60, blue: 0.00)),

        Animal(name: "Snake",    emoji: "🐍", soundFile: "snake",    soundLabel: "Hiss!",
               fact: "Snakes taste the air with their tongues — that's how they smell!",
               topColor: Color(red: 0.30, green: 0.75, blue: 0.40),
               bottomColor: Color(red: 0.10, green: 0.50, blue: 0.20)),

        Animal(name: "Tiger",    emoji: "🐯", soundFile: "tiger",    soundLabel: "Grr!",
               fact: "Every tiger's stripes are totally unique — like your fingerprint!",
               topColor: Color(red: 1.0,  green: 0.60, blue: 0.10),
               bottomColor: Color(red: 0.80, green: 0.30, blue: 0.00)),

        Animal(name: "Penguin",  emoji: "🐧", soundFile: "penguin",  soundLabel: "Squawk!",
               fact: "Penguin dads give rocks as gifts to win penguin moms over!",
               topColor: Color(red: 0.30, green: 0.60, blue: 0.90),
               bottomColor: Color(red: 0.10, green: 0.30, blue: 0.65)),

        Animal(name: "Rabbit",   emoji: "🐰", soundFile: "rabbit",   soundLabel: "Squeak!",
               fact: "Rabbits can leap higher than a kitchen counter in one jump!",
               topColor: Color(red: 1.0,  green: 0.80, blue: 0.90),
               bottomColor: Color(red: 0.90, green: 0.50, blue: 0.70)),

        Animal(name: "Fish",     emoji: "🐠", soundFile: "fish",     soundLabel: "Blub!",
               fact: "Fish never ever blink — they don't have any eyelids!",
               topColor: Color(red: 0.10, green: 0.75, blue: 0.95),
               bottomColor: Color(red: 0.00, green: 0.45, blue: 0.80)),
    ]
}
