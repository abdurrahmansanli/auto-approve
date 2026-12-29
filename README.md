<img src="AutoPress/Resources/Assets.xcassets/AppIcon.appiconset/icon_128.png" width="96" alt="">

# AutoPress

AutoPress saves you from babysitting AI apps. You give ChatGPT or Claude a long task, walk away, and come back to find it stopped minutes ago, waiting for you to click "Allow".

AutoPress is a Mac menu bar app that clicks it for you. Choose an app, type the name of a button, and AutoPress presses that button whenever it appears. It works with other Mac apps too.

## Screenshot

<img src="docs/screenshot.png" width="440" alt="The AutoPress window with a watcher that presses Apply in Claude and one that presses Allow in ChatGPT, both switched on">

## Video

[![AutoPress presses “Allow once” in ChatGPT, so ChatGPT can move a screenshot to the Trash](docs/demo.gif)](docs/autopress-demo.mp4)

## Download

1. Download the disk image (.dmg) from the [latest release](https://github.com/abdurrahmansanli/autopress/releases/latest).
2. Open it and drag AutoPress onto the Applications folder next to it.
3. Open AutoPress from Applications and click **Allow Accessibility…**. macOS requires this permission before an app can see and press buttons in other apps.

Requires macOS 15 or later. The app is notarized by Apple.

## How it works

Each watcher looks for one button in one app. You can choose:

- **The keyword.** It matches any button whose name contains it, in capitals or not. Turn on **Match the whole label only** to be stricter.
- **How to press.** Once each time the button appears, every second while it's there, or once and then stop.

If you have Claude or ChatGPT installed, AutoPress adds these watchers for you, already switched on:

- **Claude:** "Apply", "Always allow", "Allow" and "Try again"
- **ChatGPT:** "Allow" and "İzin ver", which is "Allow" in Turkish

They start pressing as soon as you allow Accessibility. You can switch off or remove any of them.

The **History** tab lists the last 500 presses, with the button, the app and the time. You can clear it at any time.

AutoPress also opens when you log in. To stop that, switch off **Open when I log in**.

## Before you allow Accessibility

Buttons like "Allow" are often there so that you can check something first. With a watcher on, AutoPress presses them without asking you, so use it only where you're happy to say yes every time. "Always allow" in Claude can also stop it asking again for the same thing, so switch that watcher off if you'd rather be asked each time.

## Privacy

AutoPress has no network code. It reads button names on your Mac to find the one you chose, and your watchers and the history of what it pressed are saved only on your Mac.

The entire app is open source, so anyone can review the code.

## Build it yourself if you want (optional)

Open `AutoPress.xcodeproj` in Xcode, choose your own team under **Signing & Capabilities**, and run the AutoPress scheme.

## Open source, at your own responsibility

This repository, its code and the AutoPress app are free and open source under the [MIT licence](LICENSE). They come as is, without any warranty. You choose which buttons AutoPress presses, and you're responsible for how you use it and for what those presses do.

## About the developer

AutoPress is made by Abdurrahman Sanli. Want to get in touch? [Message me on LinkedIn](https://www.linkedin.com/in/abdurrahmansanli/).

---

AutoPress is an independent project and isn't affiliated with or endorsed by OpenAI or Anthropic. ChatGPT and Claude are trademarks of their owners.
