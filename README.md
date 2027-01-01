<meta name="google-site-verification" content="PrAeVbwyONpQvZ1YTmxllhGwOWcfqmRg9Q2xINxf3ys" />
# 🎨 LCThemeTweak

**Theme Studio for apps running inside LiveContainer.**

LCThemeTweak adds a draggable floating button to your app. Tap it and a Theme Studio sheet slides up, where you can restyle colours, fonts, backgrounds, effects and even the feel of every tap. Because the Studio opens as a half-height sheet, you can watch your changes happen live in the app above it.

---

## ✨ Features

### 🎭 Themes

- **10 built-in themes:** Cyberpunk, Midnight, Sunset, Matrix, Gold, Sakura, Arctic, Neon Nights, Aurora and Ink
- **Save your own:** store your current look as a named theme (up to 20)
- **Share looks:** copy a theme code to your clipboard and paste it on another device
- **Delete saved themes** with a long-press

### 🌈 Colour

- **12 accent presets:** Blue, Purple, Red, Green, Orange, Cyan, Pink, Indigo, Mint, Yellow, White and Gray
- **Custom accent:** pick any colour with the full colour picker
- **Custom text colour:** applies to neutral text (black, white, grey), so red, green and link colours keep their meaning
- **Live tinting:** switches, sliders, progress bars and page controls follow your accent
- **Interface style:** follow the system, or force Dark or Light

### 🔤 Typography

- **22 fonts**, including:
  - System, Rounded, Serif and Monospace
  - Avenir Next, Helvetica Neue, Georgia, Menlo, Courier New and Futura
  - Optima, Palatino, Baskerville, Didot and Copperplate
  - American Typewriter, Marker Felt, Chalkboard SE, Noteworthy, Verdana, Trebuchet MS and Gill Sans
- **Text size slider** from 0.8× to 1.5×
- Icon fonts and rich formatted text are left alone so nothing breaks

### 🖼️ Backgrounds

- **Wallpaper** from your Photos library, or from an image on your clipboard
- **12 gradient presets:** Cyberpunk, Midnight Ocean, Sunset Vapor, Emerald Matrix, Obsidian Gold, Aurora, Rose Quartz, Arctic, Ember, Slate, Candy and Forest
- **Custom gradients** with up to three colours of your choice
- **Animated gradients** that slowly drift
- **Two placement modes:**
  - **Behind app:** replaces the app's own background (best for UIKit apps)
  - **Over app:** lays the wallpaper on top and works everywhere, including SwiftUI apps
- **Blend modes** for Over app: Normal, Soft light, Overlay, Multiply and Screen, plus an opacity slider
- **Blur:** None, Soft, Frost or Heavy
- **Darken slider** from 0% to 85% to keep text readable
- **Parallax tilt:** the background shifts subtly as you move your phone

### 🪟 Surfaces

- **Transparent bars:** navigation and tab bars let the background show through
- **List cells:** keep them as they are, or make them Glass or fully Clear

### 🌌 Atmosphere

- **Particles:** Snow, Stars, Embers or Bubbles, with an amount slider
- **Edge glow:** a soft pulsing glow around the edge of the screen in your accent colour

### 🔘 Floating button

- **Drag it anywhere:** it snaps to the nearest screen edge and remembers its position
- **Long-press** to switch the whole theme on or off instantly
- **6 icons:** palette, sparkles, moon, dot, drop and bolt
- **3 sizes** and an idle opacity slider
- **Reset position** if you ever lose it

### 📳 Feedback

- **Haptics:** Off, Soft, Light, Medium, Heavy, Rigid or Buzz
- **Click sounds:** Off, Tock, Tink, Key click, Shutter or Swoosh
- Every control in the Studio gives feedback, and so does the floating button
- A **Test feedback** button lets you try your combination
- Sounds follow your ringer switch; haptics work either way

### 🔄 Reset

- **Reset all settings** puts everything back to normal in one tap. Your saved themes are kept.

---

## 📥 Installation

1. Download **`ThemeTweak.dylib`** (or **`ThemeTweak.v1.0.dylib`**) from **Releases** (or unzip the `ThemeTweak-dylib` artifact from **Actions**).
2. Open **LiveContainer** and go to the **Tweaks** tab.
3. Import `ThemeTweak.dylib` into the **`UIAddOns`** folder (`Tweaks/UIAddOns`), or into a specific app's tweak folder if you only want it active in that app.
4. Ensure your signing certificate is imported under **LiveContainer -> Settings -> Import Certificate from SideStore/AltStore**.
5. Inside the **Tweaks** tab, tap the **Sign** icon at the top right so iOS trusts the `.dylib` (this prevents `code signature invalid (errno=1)` errors).
6. Force-close and reopen LiveContainer—the floating **Theme Studio** button will appear automatically.

> **Note:** Whenever you refresh or rotate your SideStore/AltStore certificate, re-import your certificate in LiveContainer Settings and tap **Sign** in the Tweaks tab again.

---

## 🚀 Quick start

1. Tap the floating button to open **Theme Studio**.
2. Tap a theme card under **Themes** for an instant makeover.
3. Fine-tune anything below it: colours, fonts, background, effects and feedback.
4. Tap **Done**, or swipe the sheet down.
5. Long-press the floating button any time to toggle the theme off and on.

---

## 🛠️ Building

The tweak is a single file, `ThemeTweak.m`, built into a `.dylib` by GitHub Actions on every push to `main` (see `.github/workflows/build.yml`). The compile step must link these frameworks:

```
-framework Foundation
-framework UIKit
-framework CoreGraphics
-framework QuartzCore
-framework PhotosUI
-framework AudioToolbox
```

After a successful run, download the **ThemeTweak-dylib** artifact, unzip it, and add `ThemeTweak.dylib` as a tweak in LiveContainer.

---

## ⚠️ Good to know

- **SwiftUI text** can't be restyled from outside the app, so fonts and text colour only affect UIKit text.
- **Behind app** mode can't clear backgrounds that SwiftUI draws itself. Switch to **Over app** if nothing seems to change.
- **Settings are stored per app.** Each app you run the tweak in keeps its own theme.
- **Sounds are muted** when your ringer switch is on silent.

---

## 📱 Requirements

- iOS 15 or later
- An arm64 iPhone or iPad
- LiveContainer

---

*Made for LiveContainer.*
