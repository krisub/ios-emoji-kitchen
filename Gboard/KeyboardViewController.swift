//
//  KeyboardViewController.swift
//  Gboard
//  krisub@
//

import UIKit
import ISEmojiView /// [ISEmojiView](github.com/isaced/ISEmojiView)

class KeyboardViewController: UIInputViewController, EmojiViewDelegate {
    var topBarView: UIView!
    var equationStackView: UIStackView!
    var leftEmojiLabel: UILabel!
    var plusLabel: UILabel!
    var rightEmojiLabel: UILabel!
    var equalsLabel: UILabel!
    var resultImageView: UIImageView!

    var selectedEmojis: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.subviews.forEach { $0.removeFromSuperview() }

        setupTopBarInterface()
        setupEmojiKeyboard()
    }

    func setupEmojiKeyboard() {
        let categories = organizeEmojisIntoCategories()
        
        let keyboardSettings = KeyboardSettings(bottomType: .categories)
        keyboardSettings.customEmojis = categories
        keyboardSettings.countOfRecentsEmojis = 30
        keyboardSettings.updateRecentEmojiImmediately = true
        keyboardSettings.isShowPopPreview = true
        keyboardSettings.needToShowAbcButton = false
        
        let emojiView = EmojiView(keyboardSettings: keyboardSettings)
        emojiView.translatesAutoresizingMaskIntoConstraints = false
        emojiView.delegate = self
        self.view.addSubview(emojiView)

        emojiView.backgroundColor = .clear
        DispatchQueue.main.async {
            for subview in emojiView.subviews {
                if String(describing: type(of: subview)).contains("EmojiCollectionView") {
                    subview.backgroundColor = .clear
                    for child in subview.subviews {
                        if let collectionView = child as? UICollectionView {
                            collectionView.backgroundColor = .clear
                        }
                    }
                }
            }
        }
        
        NSLayoutConstraint.activate([
            emojiView.topAnchor.constraint(equalTo: topBarView.bottomAnchor),
            emojiView.leftAnchor.constraint(equalTo: view.leftAnchor),
            emojiView.rightAnchor.constraint(equalTo: view.rightAnchor),
            emojiView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

//    func organizeEmojisIntoCategories() -> [ISEmojiView.EmojiCategory] {
//        var categoryMap: [String: [ISEmojiView.Emoji]] = [:]
//        
//        for emojiString in EmojiList.all {
//            if let data = EmojiKitchen.shared.getCombinations(for: emojiString) {
//                let catName = mapCategoryName(data.category ?? "other")
//                let emojiItem = ISEmojiView.Emoji(emojis: [emojiString])
//                
//                if categoryMap[catName] != nil {
//                    categoryMap[catName]?.append(emojiItem)
//                } else {
//                    categoryMap[catName] = [emojiItem]
//                }
//            }
//        }
//        
//        let sortOrder = [
//            "Smileys", "People", "Animals", "Food", "Travel", "Activities", "Objects", "Symbols", "Flags", "Other"
//        ]
//        
//        var finalCategories: [ISEmojiView.EmojiCategory] = []
//        
//        for key in sortOrder {
//            if let values = categoryMap[key] {
//                let iconName = getIconName(for: key)
//                let categoryType: ISEmojiView.Category = .custom(key, iconName)
//                let category = ISEmojiView.EmojiCategory(category: categoryType, emojis: values)
//                finalCategories.append(category)
//            }
//        }
//        
//        return finalCategories
//    }
    
    func organizeEmojisIntoCategories() -> [ISEmojiView.EmojiCategory] {
        let mapping: [(name: String, emojis: [String])] = [
            ("Smileys", EmojiList.smileys),
            ("People", EmojiList.people),
            ("Animals", EmojiList.animals),
            ("Food", EmojiList.food),
            ("Travel", EmojiList.travel),
            ("Activities", EmojiList.activities),
            ("Objects", EmojiList.objects),
            ("Symbols", EmojiList.symbols),
            ("Flags", EmojiList.flags),
            ("Other", EmojiList.other)
        ]
        
        var finalCategories: [ISEmojiView.EmojiCategory] = []
        
        for (key, emojiStrings) in mapping {
            if !emojiStrings.isEmpty {
                let emojiItems = emojiStrings.map { ISEmojiView.Emoji(emojis: [$0]) }
                let iconName = getIconName(for: key)
                let categoryType: ISEmojiView.Category = .custom(key, iconName)
                let category = ISEmojiView.EmojiCategory(category: categoryType, emojis: emojiItems)
                finalCategories.append(category)
            }
        }
        
        return finalCategories
    }

    func emojiViewDidSelectEmoji(_ emoji: String, emojiView: EmojiView) {
        if selectedEmojis.count >= 2 {
            selectedEmojis = [emoji]
        } else {
            selectedEmojis.append(emoji)
        }
        updateTopBar()
    }
    
    func emojiViewDidPressChangeKeyboardButton(_ emojiView: EmojiView) {
        self.advanceToNextInputMode()
    }
    
    func emojiViewDidPressDeleteBackwardButton(_ emojiView: EmojiView) {
        if !selectedEmojis.isEmpty {
            selectedEmojis.removeAll()
            updateTopBar()
        } else {
            textDocumentProxy.deleteBackward()
        }
    }
    
    func emojiViewDidPressDismissKeyboardButton(_ emojiView: EmojiView) {
        self.dismissKeyboard()
    }
    
    func setupTopBarInterface() {
        topBarView = UIView()
        topBarView.backgroundColor = .clear
        topBarView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(topBarView)
        
        equationStackView = UIStackView()
        equationStackView.axis = .horizontal
        equationStackView.alignment = .center
        equationStackView.distribution = .equalSpacing
        equationStackView.spacing = 8
        equationStackView.translatesAutoresizingMaskIntoConstraints = false
        topBarView.addSubview(equationStackView)

        leftEmojiLabel = createEmojiLabel()
        plusLabel = createTextLabel(text: "+")
        rightEmojiLabel = createEmojiLabel()
        equalsLabel = createTextLabel(text: "=")
        
        resultImageView = UIImageView()
        resultImageView.contentMode = .scaleAspectFit
        resultImageView.translatesAutoresizingMaskIntoConstraints = false
        resultImageView.widthAnchor.constraint(equalToConstant: 40).isActive = true
        resultImageView.heightAnchor.constraint(equalToConstant: 40).isActive = true

        leftEmojiLabel.isUserInteractionEnabled = true
        rightEmojiLabel.isUserInteractionEnabled = true
        resultImageView.isUserInteractionEnabled = true

        let leftTap = UITapGestureRecognizer(target: self, action: #selector(handleLeftEmojiTap))
        leftEmojiLabel.addGestureRecognizer(leftTap)
        
        let rightTap = UITapGestureRecognizer(target: self, action: #selector(handleRightEmojiTap))
        rightEmojiLabel.addGestureRecognizer(rightTap)
        
        let resultTap = UITapGestureRecognizer(target: self, action: #selector(handleResultTap))
        resultImageView.addGestureRecognizer(resultTap)

        equationStackView.addArrangedSubview(leftEmojiLabel)
        equationStackView.addArrangedSubview(plusLabel)
        equationStackView.addArrangedSubview(rightEmojiLabel)
        equationStackView.addArrangedSubview(equalsLabel)
        equationStackView.addArrangedSubview(resultImageView)

        NSLayoutConstraint.activate([
            topBarView.topAnchor.constraint(equalTo: view.topAnchor),
            topBarView.leftAnchor.constraint(equalTo: view.leftAnchor),
            topBarView.rightAnchor.constraint(equalTo: view.rightAnchor),
            topBarView.heightAnchor.constraint(equalToConstant: 60),
            
            equationStackView.centerXAnchor.constraint(equalTo: topBarView.centerXAnchor),
            equationStackView.centerYAnchor.constraint(equalTo: topBarView.centerYAnchor),
            equationStackView.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        updateTopBar()
    }

    @objc func handleLeftEmojiTap() {
        if !selectedEmojis.isEmpty {
            selectedEmojis.remove(at: 0)
            updateTopBar()
        }
    }

    @objc func handleRightEmojiTap() {
        if selectedEmojis.count > 1 {
            selectedEmojis.remove(at: 1)
            updateTopBar()
        }
    }
    
    @objc func handleResultTap() {
        guard let image = resultImageView.image else { return }

        UIPasteboard.general.image = image

        selectedEmojis.removeAll()
        updateTopBar()
        
    }
    
    func updateTopBar() {
        leftEmojiLabel.text = ""
        rightEmojiLabel.text = ""
        plusLabel.isHidden = true
        rightEmojiLabel.isHidden = true
        equalsLabel.isHidden = true
        resultImageView.isHidden = true
        resultImageView.image = nil
        
        if selectedEmojis.count >= 1 {
            leftEmojiLabel.text = selectedEmojis[0]
            plusLabel.isHidden = false
        }
        
        if selectedEmojis.count == 2 {
            rightEmojiLabel.text = selectedEmojis[1]
            rightEmojiLabel.isHidden = false
            equalsLabel.isHidden = false
            resultImageView.isHidden = false
            
            handleCombination(left: selectedEmojis[0], right: selectedEmojis[1])
        }
    }
    
    func handleCombination(left: String, right: String) {
        resultImageView.alpha = 0.5
        
        DispatchQueue.global(qos: .userInitiated).async {
            guard let urlString = EmojiKitchen.shared.getCombinationUrl(left: left, right: right),
                  let url = URL(string: urlString),
                  let data = try? Data(contentsOf: url),
                  let image = UIImage(data: data) else {
                
                DispatchQueue.main.async {
                    self.resultImageView.image = UIImage(systemName: "questionmark.circle")
                    self.resultImageView.alpha = 1.0
                }
                return
            }
            
            DispatchQueue.main.async {
                self.resultImageView.image = image
                self.resultImageView.alpha = 1.0
                UIPasteboard.general.image = image
            }
        }
    }
    
    func createEmojiLabel() -> UILabel {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 32)
        return label
    }
    
    func createTextLabel(text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.textColor = .systemGray
        return label
    }
    
    func mapCategoryName(_ raw: String) -> String {
        let r = raw.lowercased()
        if r.contains("smiley") || r.contains("emotion") { return "Smileys" }
        if r.contains("people") || r.contains("body") { return "Smileys" }
        if r.contains("animal") || r.contains("nature") { return "Animals" }
        if r.contains("food") || r.contains("drink") { return "Food" }
        if r.contains("travel") || r.contains("place") { return "Travel" }
        if r.contains("activit") { return "Activities" }
        if r.contains("object") { return "Objects" }
        if r.contains("symbol") { return "Symbols" }
        if r.contains("flag") { return "Flags" }
        return "Symbols"
    }

    func getIconName(for category: String) -> String {
        switch category {
        case "Smileys": return "ic_smileys_people"
        case "Animals": return "ic_animals_nature"
        case "Food": return "ic_food_drink"
        case "Travel": return "ic_travel_places"
        case "Activities": return "ic_activity"
        case "Objects": return "ic_objects"
        case "Symbols": return "ic_symbols"
        case "Flags": return "ic_flags"
        default: return "ic_symbols"
        }
    }
}
