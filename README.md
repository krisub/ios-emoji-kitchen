# Emoji Kitchen

The [Gboard Emoji Kitchen](https://jenniferdaniel.substack.com/p/introducing-emoji-kitchen-) for iOS, available as both a standalone app and a custom keyboard extension. Mix your favorite emojis to create unique combinations and paste them anywhere!! (ﾉ◕ヮ◕)ﾉ*:･ﾟ✧

The metadata for the Gboard emoji mashups was provided by [xsalazar's emoji-kitchen](github.com/xsalazar/emoji-kitchen).

The layout for the emoji keyboard extension was provided by [isaced's ISEmojiView](https://github.com/isaced/ISEmojiView), which is a package dependency.

(Tested on iOS 26 with both Xcode and AltStore.)

## Usage

### Main App
The main app allows you to browse all possible combinations and save them to your clipboard.

![Main App Screenshot](Images/main_app.png)

1. **Browse Combos**: Use the first tab to browse all possible combinations. Tapping one will fill in the equation with the emojis to use.
2. **Browse Categories**: Use the bottom tabs (swipe right) to filter specific base emojis by category (Smileys, Animals, Food, etc.).
3. **Select Emojis**: Choose a base emoji on the second tab, or use the **Randomize** buttons (dice icons) to let fate decide.
4. **View Result**: The mixed emoji will appear on the righthand side of the equation.
5. **Copy**: Tap the **Copy** button to save the image to your clipboard. 

---

### Keyboard Extension

The keyboard extension brings the Gboard Emoji Kitchen directly into your chat apps (Messages, WhatsApp, Discord, etc.).

![Keyboard Extension Screenshot](Images/keyboard.png)

1. **Enable the Keyboard**: Go to iOS Settings → General → Keyboard → Keyboards → Add New Keyboard → **Emoji Kitchen**.
2. **Allow Full Access**: Tap the keyboard in the list and toggle **Allow Full Access** (Required to fetch images and copy to clipboard).
3. **Activate Keyboard**: Tap the globe icon in the bottom left and select **Emoji Kitchen** from the list.
4. **Mix Emojis**:
   - Tap an emoji to set it as the **left** base.
   - Tap another emoji to set it as the **right** base.
   - The top bar will show your equation: `Emoji + Emoji = Result`.
   - Once a mixed emoji is visible, it is automatically copied to your clipboard and can be pasted as a message attachment.
5. **Clear Equation**:
   - Tap the **Result Image** in the top bar (this will also copy the mixed emoji to your clipboard) to clear the entire equation.

> **Tip:** You can tap the left or right emoji in the top bar to remove just that selection.

---

## Installation

### Option 1: Install via IPA
If you don't want to use Xcode, you can install the pre-compiled app using a sideloading tool.

1. Go to the Releases page of this repository.
2. Download the latest `Emoji.Kitchen.ipa` file.
3. Install the IPA using your preferred tool:
   - **[AltStore](https://altstore.io/)** (Recommended)
   - **[Sideloadly](https://sideloadly.io/)**
   - **[TrollStore](https://github.com/opa334/TrollStore)** (If supported by your device/version)

### Option 2: Build IPA from Source

Follow these steps to build the .ipa file yourself using Xcode and a (free!) Apple Developer account. All you need is a valid Apple ID. Developers modifying this source code should use this option.

#### Step 0: Clone the project

1. Open Terminal
2. Clone the project from GitHub using the repository URL

```zsh
git clone https://github.com/krisub/ios-emoji-kitchen.git
````

3. Navigate to the project folder and open the Xcode project or workspace

```zsh
cd ios-emoji-kitchen
open `Emoji Kitchen.xcodeproj`
```

---

#### Step 1: Archive the app in Xcode

1. Open your project in Xcode
2. Select Any iOS Device (arm64) or a generic iOS device as the run destination (not a simulator)
3. In the menu bar, go to `Product` → `Archive`
4. Wait for the archive process to finish. Organizer will open automatically

---

#### Step 2: Go to the archive folder

1. In Finder, press `Cmd + Shift + G` (Go to Folder)
2. Paste this path exactly:

```
~/Library/Developer/Xcode/Archives
```

3. Press Enter
4. Open the folder for today’s date. Inside you will find your `.xcarchive` file

**Note:** Library is hidden by default, so you will not see it if you browse normally

**Note:** Alternatively, to find the .xcarchive file, you can right-click in Organizer → Show in Finder

---

#### Step 3: Find the .app inside the archive

1. Right-click your `.xcarchive`
2. Choose `Show Package Contents`
3. Navigate to:

```
Products/Applications/
```

4. Inside you will find:

```
Emoji Kitchen.app
```

---

#### Step 4: Create the IPA manually

1. Create a folder anywhere, for example on the Desktop, named exactly:

```
Payload
```

2. Copy `Emoji Kitchen.app` into the `Payload` folder

The folder structure should now look like this:

```
Payload/
 └── Emoji Kitchen.app
```

---

#### Step 5: Zip it into an IPA

**Using Finder**

1. Right-click the `Payload` folder
2. Choose `Compress "Payload"`
3. Rename the resulting zip file to `Emoji Kitchen.ipa`

**Using Terminal**

```zsh
cd /path/to/folder/containing/Payload
zip -r Emoji Kitchen.ipa Payload
```

---

#### Step 6: Install the IPA on your device

You can install the IPA using one of the following methods:

* Xcode → Devices and Simulators
* Apple Configurator
* AltStore/Sideloadly/etc. (AltStore is recommended as Sideloadly has known issues with signing app extensions)
* ideviceinstaller (macOS/Linux)

**Notes:**

Regardless of installation method:
* The app will only install on devices tied to your Apple ID
* It will stop launching after approximately 7 days, unless you have a paid Apple developer account
* You will need to re-sign or re-install after expiration
