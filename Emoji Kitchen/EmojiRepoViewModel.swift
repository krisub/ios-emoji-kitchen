//
//  EmojiRepoViewModel.swift
//  Emoji Kitchen
//  krisub@
//

import SwiftUI
import Combine

enum BottomPageState {
    case allMixed
    case basePicker
    case specificMixed
}

struct MixedEmojiItem: Identifiable {
    let id = UUID()
    let leftBase: String
    let rightBase: String
    let imageUrl: URL
}

struct EmojiCategory: Identifiable {
    let id = UUID()
    let name: String
    var emojis: [String]
}

@MainActor
class EmojiRepositoryViewModel: ObservableObject {
    @Published var currentPage: BottomPageState = .allMixed

    @Published var allCombinations: [MixedEmojiItem] = []
    @Published var categorizedBaseEmojis: [EmojiCategory] = []
    @Published var specificCombinations: [MixedEmojiItem] = []
    @Published var isLoading = false
    
    @Published var selectedLeft: String = "😀"
    @Published var selectedRight: String = "☕️"
    @Published var selectedResultUrl: URL?
    
    @Published var showToast: Bool = false
    @Published var toastMessage: String = ""
    
    private var currentAvailableRightEmojis: [String] = []

    private let categoryOrder: [String] = [
        "Smileys and Emotions",
        "Animals and Nature",
        "Food and Drink",
        "Travel and Places",
        "Activities and Events",
        "Objects",
        "Symbols",
        "Other"
    ]
    
    private var allBaseEmojis: [String] {
        return EmojiList.smileys +
               EmojiList.people +
               EmojiList.animals +
               EmojiList.food +
               EmojiList.travel +
               EmojiList.activities +
               EmojiList.objects +
               EmojiList.symbols +
               EmojiList.flags +
               EmojiList.other
    }

    init() {
        loadAllData()
    }
    
    func loadAllData() {
        isLoading = true
        let emojisToLoad = self.allBaseEmojis
        
        Task.detached(priority: .userInitiated) {
            var loadedItems: [MixedEmojiItem] = []
            var tempCategories: [String: [String]] = [:]
            
            let kitchen = await EmojiKitchen.shared
            
            for baseEmoji in emojisToLoad {
                if let data = await kitchen.getCombinations(for: baseEmoji) {

                    let rawCat = (data.category ?? "other").lowercased()
                    let displayTitle = await self.mapToDisplayCategory(rawCat)
                    
                    if tempCategories[displayTitle] != nil {
                        tempCategories[displayTitle]?.append(baseEmoji)
                    } else {
                        tempCategories[displayTitle] = [baseEmoji]
                    }
                    
                    for (rightCodepoint, combos) in data.combinations {
                        if let validCombo = combos.first(where: { $0.isLatest }),
                           let url = URL(string: validCombo.gStaticUrl),
                           let rightEmoji = await kitchen.emoji(from: rightCodepoint) {
                            
                            loadedItems.append(MixedEmojiItem(
                                leftBase: baseEmoji,
                                rightBase: rightEmoji,
                                imageUrl: url
                            ))
                        }
                    }
                }
            }

            let finalCategories = tempCategories.map { key, value in
                EmojiCategory(name: key, emojis: value)
            }.sorted { cat1, cat2 in
                let index1 = self.categoryOrder.firstIndex(of: cat1.name) ?? 999
                let index2 = self.categoryOrder.firstIndex(of: cat2.name) ?? 999
                return index1 < index2
            }
            
            let items = loadedItems // let is sendable safe
            
            await MainActor.run {
                self.allCombinations = items
                self.categorizedBaseEmojis = finalCategories
                self.isLoading = false
                self.updateSelection(left: self.selectedLeft, right: self.selectedRight)
            }
        }
    }

    private func mapToDisplayCategory(_ raw: String) -> String {
        if raw.contains("smiley") || raw.contains("emotion") || raw.contains("people") { return "Smileys and Emotions" }
        if raw.contains("animal") || raw.contains("nature") { return "Animals and Nature" }
        if raw.contains("food") || raw.contains("drink") { return "Food and Drink" }
        if raw.contains("travel") || raw.contains("place") { return "Travel and Places" }
        if raw.contains("activit") || raw.contains("event") { return "Activities and Events" }
        if raw.contains("object") { return "Objects" }
        if raw.contains("symbol") { return "Symbols" }
        return "Other"
    }
    
    func updateSelection(left: String, right: String) {
        selectedLeft = left
        selectedRight = right
        
        if let urlString = EmojiKitchen.shared.getCombinationUrl(left: left, right: right) {
            selectedResultUrl = URL(string: urlString)
        } else {
            selectedResultUrl = nil
        }
        
        if let data = EmojiKitchen.shared.getCombinations(for: left) {
            currentAvailableRightEmojis = data.combinations.keys.compactMap { key in
                EmojiKitchen.shared.emoji(from: key)
            }
        } else {
            currentAvailableRightEmojis = []
        }

        updateSpecificCombinations(for: left)
    }
    
    private func updateSpecificCombinations(for base: String) {
        specificCombinations = allCombinations.filter { $0.leftBase == base }
    }
    
    func selectBaseEmojiFromPicker(_ emoji: String) {
        let defaultRight = EmojiKitchen.shared.emoji(from: EmojiKitchen.shared.getCombinations(for: emoji)?.combinations.keys.first ?? "") ?? "❓"
        updateSelection(left: emoji, right: defaultRight)
        
        withAnimation {
            currentPage = .specificMixed
        }
    }
    
    func randomizeAll() {
        guard let randomLeft = allBaseEmojis.randomElement() else { return }
        guard let data = EmojiKitchen.shared.getCombinations(for: randomLeft),
              !data.combinations.isEmpty,
              let randomRightKey = data.combinations.keys.randomElement(),
              let randomRightEmoji = EmojiKitchen.shared.emoji(from: randomRightKey) else {
            randomizeAll()
            return
        }
        updateSelection(left: randomLeft, right: randomRightEmoji)
    }
    
    func randomizeLeftOnly() {
        guard let newLeft = allBaseEmojis.randomElement() else { return }
        guard let data = EmojiKitchen.shared.getCombinations(for: newLeft) else {
            randomizeLeftOnly()
            return
        }
        let validRights = data.combinations.keys.compactMap { EmojiKitchen.shared.emoji(from: $0) }
        
        if validRights.contains(selectedRight) {
            updateSelection(left: newLeft, right: selectedRight)
        } else if let randomNewRight = validRights.randomElement() {
            updateSelection(left: newLeft, right: randomNewRight)
        }
    }
    
    func randomizeRightOnly() {
        guard !currentAvailableRightEmojis.isEmpty,
              let randomRight = currentAvailableRightEmojis.randomElement() else { return }
        
        updateSelection(left: selectedLeft, right: randomRight)
    }
    
    func clear() {
        updateSelection(left: "😀", right: "☕️")
    }
    
    func copyImageToClipboard() {
        guard let url = selectedResultUrl else { return }
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if let image = UIImage(data: data) {
                    UIPasteboard.general.image = image
                    await MainActor.run {
                        self.toastMessage = "Copied to clipboard!"
                        self.showToast = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            self.showToast = false
                        }
                    }
                }
            } catch { print("Failed copy") }
        }
    }
}
