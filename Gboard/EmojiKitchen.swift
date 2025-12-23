//
//  EmojiKitchen.swift
//  Gboard
//  krisub@
//

import UIKit

struct EmojiData: Codable {
    let category: String?
    let combinations: [String: [EmojiCombination]]
}

struct EmojiCombination: Codable {
    let gStaticUrl: String
    let isLatest: Bool
}

class EmojiKitchen {
    static let shared = EmojiKitchen()
    
    func toCodepoint(emoji: String) -> String {
        return emoji.unicodeScalars.map { String(format: "%x", $0.value) }.joined(separator: "-")
    }
    
    func emoji(from codepoint: String) -> String? {
        let parts = codepoint.split(separator: "-")
        var scalars: [UnicodeScalar] = []
        for part in parts {
            if let value = Int(part, radix: 16), let scalar = UnicodeScalar(value) {
                scalars.append(scalar)
            } else {
                return nil
            }
        }
        return String(String.UnicodeScalarView(scalars))
    }
    
    func getCombinations(for emoji: String) -> EmojiData? {
        let code = toCodepoint(emoji: emoji)
        return loadDataFor(codepoint: code)?.0
    }
    
    func getCombinationUrl(left: String, right: String) -> String? {
        let leftCode = toCodepoint(emoji: left)
        let rightCode = toCodepoint(emoji: right)
        
        guard let (data, _) = loadDataFor(codepoint: leftCode) else {
            return nil
        }

        if let combos = data.combinations[rightCode] {
            return combos.first(where: { $0.isLatest })?.gStaticUrl
        }

        let altRightCode = toggleFe0f(code: rightCode)
        if let combos = data.combinations[altRightCode] {
            return combos.first(where: { $0.isLatest })?.gStaticUrl
        }
        
        return nil
    }
    
    private func loadDataFor(codepoint: String) -> (EmojiData, String)? {
        let candidates = [codepoint, toggleFe0f(code: codepoint)]
        
        for candidate in candidates {
            if let url = Bundle.main.url(forResource: candidate, withExtension: "json", subdirectory: "EmojiData") {
                if let data = try? Data(contentsOf: url),
                   let emojiData = try? JSONDecoder().decode(EmojiData.self, from: data) {
                    return (emojiData, candidate)
                }
            }
        }
        return nil
    }
    
    private func toggleFe0f(code: String) -> String {
        if code.hasSuffix("-fe0f") {
            return code.replacingOccurrences(of: "-fe0f", with: "")
        } else {
            return code + "-fe0f"
        }
    }
}
