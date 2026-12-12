import Foundation

/// The developer an app's copyright notice names, such as "Logitech" in
/// "Copyright © 2019 Logitech. All rights reserved.".
enum CopyrightHolder {
    /// Words of a copyright notice that never name its holder.
    private static let ignoredWords: Set<String> = [
        "copyright", "©", "(c)", "c", "all", "rights", "reserved", "the", "by", "and", "inc", "llc", "ltd"
    ]
    /// Shorter names are too generic to recognize a vendor's folders by.
    static let minimumLength = 3

    /// The first word of the notice that isn't one of its usual words or a year, or `nil`.
    static func name(in copyright: String) -> String? {
        let words = copyright
            .split { $0.isWhitespace }
            .map { $0.trimmingCharacters(in: .punctuationCharacters.subtracting(.init(charactersIn: "()"))) }
        return words.first { word in
            word.count >= minimumLength
                && !ignoredWords.contains(word.lowercased())
                && !word.allSatisfy { $0.isNumber || $0 == "-" || $0 == "–" }
        }
    }
}
