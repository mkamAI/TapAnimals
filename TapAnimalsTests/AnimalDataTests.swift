import XCTest
@testable import TapAnimals

final class AnimalDataTests: XCTestCase {

    // MARK: - Catalogue size

    func testCatalogueContainsTwentyAnimals() {
        XCTAssertEqual(Animal.all.count, 20,
            "Animal.all must contain exactly 20 animals")
    }

    // MARK: - Field completeness

    func testAllNamesAreNonEmpty() {
        for animal in Animal.all {
            XCTAssertFalse(animal.name.isEmpty,
                "Animal has an empty name")
        }
    }

    func testAllEmojisAreNonEmpty() {
        for animal in Animal.all {
            XCTAssertFalse(animal.emoji.isEmpty,
                "\(animal.name) has an empty emoji")
        }
    }

    func testAllSoundFilesAreNonEmpty() {
        for animal in Animal.all {
            XCTAssertFalse(animal.soundFile.isEmpty,
                "\(animal.name) has an empty soundFile")
        }
    }

    func testAllSoundLabelsAreNonEmpty() {
        for animal in Animal.all {
            XCTAssertFalse(animal.soundLabel.isEmpty,
                "\(animal.name) has an empty soundLabel")
        }
    }

    // MARK: - Uniqueness

    func testAllNamesAreUnique() {
        let names = Animal.all.map(\.name)
        let unique = Set(names)
        XCTAssertEqual(names.count, unique.count,
            "Duplicate animal names found: \(names)")
    }

    func testAllSoundFilesAreUnique() {o
        let files = Animal.all.map(\.soundFile)
        let unique = Set(files)
        XCTAssertEqual(files.count, unique.count,
            "Duplicate soundFile values found: \(files)")
    }

    func testAllEmojisAreUnique() {
        let emojis = Animal.all.map(\.emoji)
        let unique = Set(emojis)
        XCTAssertEqual(emojis.count, unique.count,
            "Duplicate emojis found: \(emojis)")
    }

    // MARK: - Sound file naming conventionota

    func testSoundFilesContainNoSpacesOrExtensions() {
        for animal in Animal.all {
            XCTAssertFalse(animal.soundFile.contains(" "),
                "\(animal.name).soundFile '\(animal.soundFile)' must not contain spaces")
            XCTAssertFalse(animal.soundFile.contains("."),
                "\(animal.name).soundFile '\(animal.soundFile)' must not include a file extension")
        }
    }

    func testSoundFilesAreLowercased() {
        for animal in Animal.all {
            XCTAssertEqual(animal.soundFile, animal.soundFile.lowercased(),
                "\(animal.name).soundFile '\(animal.soundFile)' should be lowercase")
        }
    }

    // MARK: - Specific animals present

    func testExpectedAnimalsArePresent() {
        let names = Set(Animal.all.map(\.name))
        let expected = ["Dog", "Cat", "Cow", "Lion", "Elephant",
                        "Duck", "Frog", "Horse", "Pig", "Sheep",
                        "Monkey", "Chicken", "Bear", "Owl", "Bee",
                        "Snake", "Tiger", "Penguin", "Rabbit", "Fish"]
        for name in expected {
            XCTAssertTrue(names.contains(name),
                "Expected animal '\(name)' not found in Animal.all")
        }
    }

    // MARK: - Name formatting

    func testAllNamesStartWithUppercase() {
        for animal in Animal.all {
            guard let first = animal.name.first else {
                XCTFail("\(animal.name) is unexpectedly empty")
                continue
            }
            XCTAssertTrue(first.isUppercase,
                "'\(animal.name)' should start with an uppercase letter")
        }
    }

    // MARK: - Sound label formatting

    /// Every sound label should end with "!" for consistent on-screen presentation
    /// (e.g. "Woof!", "Meow!"). Catches accidental typos like missing punctuation.
    func testAllSoundLabelsEndWithExclamation() {
        for animal in Animal.all {
            XCTAssertTrue(animal.soundLabel.hasSuffix("!"),
                "\(animal.name).soundLabel '\(animal.soundLabel)' should end with '!'")
        }
    }

    // MARK: - Emoji validity

    /// Each emoji field must render as exactly one visible character (one Unicode
    /// extended grapheme cluster). This catches accidental double-emoji entries
    /// or whitespace padding.
    func testAllEmojisAreSingleGraphemeCluster() {
        for animal in Animal.all {
            XCTAssertEqual(animal.emoji.count, 1,
                "\(animal.name).emoji '\(animal.emoji)' should be a single grapheme cluster, got \(animal.emoji.count)")
        }
    }

    /// Each emoji field should actually contain an emoji character (Unicode
    /// category So/Sm/Cs or a recognised emoji scalar).
    func testAllEmojisContainEmoji() {
        for animal in Animal.all {
            let hasEmoji = animal.emoji.unicodeScalars.contains {
                $0.properties.isEmoji && $0.value > 0x231A  // skip plain ASCII "emoji"
            }
            XCTAssertTrue(hasEmoji,
                "\(animal.name).emoji '\(animal.emoji)' does not appear to contain a real emoji")
        }
    }

    // MARK: - UUID stability

    /// Animal.all is a `static let`, so the same Animal instances — and therefore
    /// the same UUIDs — must be returned on every access within a process.
    func testAnimalIDsAreStableAcrossAccesses() {
        let ids1 = Animal.all.map(\.id)
        let ids2 = Animal.all.map(\.id)
        XCTAssertEqual(ids1, ids2,
            "Animal IDs changed between accesses — 'static let' invariant broken")
    }

    // MARK: - No duplicate IDs at runtime

    func testAllIDsAreUnique() {
        let ids = Animal.all.map(\.id)
        let unique = Set(ids)
        XCTAssertEqual(ids.count, unique.count,
            "Duplicate UUIDs found in Animal.all")
    }
}
