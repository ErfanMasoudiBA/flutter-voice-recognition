# 🎤 Voice Recognition Flutter App

A powerful Flutter application that converts speech to text with support for both **Persian (Farsi)** and **English** languages. This app provides real-time speech recognition with continuous listening capabilities and an intuitive bilingual interface.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=ios&logoColor=white)

## ✨ Features

- 🗣️ **Real-time Speech Recognition** - Convert speech to text instantly
- 🌍 **Bilingual Support** - Persian (فارسی) and English languages
- ⏱️ **Continuous Listening** - Listen for up to 3 minutes with 60-second pause tolerance
- 📱 **Responsive UI** - Clean, modern interface that adapts to selected language
- 🎯 **Confidence Indicator** - Visual feedback on recognition accuracy
- 🔄 **Language Switching** - Easy toggle between Persian and English
- 📝 **Text Management** - Clear and manage recognized text
- 🎨 **RTL Support** - Proper right-to-left text direction for Persian

## 📱 Screenshots

_Add your app screenshots here_

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>=2.17.0)
- Dart SDK (>=2.17.0)
- Android Studio / VS Code
- Android device/emulator or iOS device/simulator

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/yourusername/voice-recognition-flutter.git
   cd voice-recognition-flutter
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Platform-specific setup**

   **For Android:**
   Add the following permissions to `android/app/src/main/AndroidManifest.xml`:

   ```xml
   <uses-permission android:name="android.permission.RECORD_AUDIO" />
   <uses-permission android:name="android.permission.INTERNET" />
   ```

   **For iOS:**
   Add the following to `ios/Runner/Info.plist`:

   ```xml
   <key>NSMicrophoneUsageDescription</key>
   <string>This app needs access to microphone for speech recognition</string>
   <key>NSSpeechRecognitionUsageDescription</key>
   <string>This app needs access to speech recognition</string>
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  speech_to_text: ^6.3.0
  cupertino_icons: ^1.0.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^2.0.0
```

## 🔧 Configuration

### Supported Languages

- **Persian (Farsi)**: `fa_IR`
- **English**: `en_US`

You can easily add more languages by:

1. Adding the locale to the `_languageOptions` map
2. Adding corresponding UI translations
3. Ensuring the device supports the language

### Customization

The app is designed to be easily customizable:

- **Colors**: Modify the color scheme in the widget build methods
- **Timeouts**: Adjust `listenFor` and `pauseFor` durations
- **UI Text**: Update the `_languageOptions` map for translations
- **Confidence Thresholds**: Modify confidence level indicators

## 🏗️ Project Structure

```
lib/
├── main.dart           # App entry point
└── voice_page.dart     # Main voice recognition page
```

## 🎯 Usage

1. **Launch the app** and grant microphone permissions
2. **Select your preferred language** using the language button in the top bar
3. **Tap the microphone button** to start speech recognition
4. **Speak clearly** - the app will display recognized text in real-time
5. **Use the clear button** to reset the text
6. **Tap stop** when finished speaking

### Tips for Better Recognition

- Speak clearly and at a moderate pace
- Use the app in a quiet environment
- Ensure your device supports the selected language
- For Persian: Make sure Persian keyboard/language is installed on your device

## 🌟 Key Features Explained

### Continuous Listening

- Listens for up to 180 seconds continuously
- Allows pauses up to 60 seconds
- Perfect for long dictations or conversations

### Bilingual Interface

- Automatic UI translation based on selected language
- RTL (Right-to-Left) text support for Persian
- Seamless language switching

### Confidence Indicator

- Visual progress bar showing recognition confidence
- Color-coded feedback (Green: High, Orange: Medium, Red: Low)
- Helps users understand recognition quality

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🐛 Known Issues

- Speech recognition accuracy may vary based on device and environment
- Persian recognition requires device language support
- Continuous listening may drain battery faster

## 🔮 Future Enhancements

- [ ] Add more language support (Arabic, French, German, etc.)
- [ ] Save/Export recognized text
- [ ] Voice commands for app control
- [ ] Offline speech recognition
- [ ] Custom vocabulary support
- [ ] Dark mode theme
- [ ] Audio recording alongside transcription

## 📞 Support

If you encounter any issues or have questions:

- Open an issue on GitHub
- Check the Flutter speech_to_text plugin documentation
- Ensure your device supports speech recognition for the selected language

## 🙏 Acknowledgments

- [speech_to_text](https://pub.dev/packages/speech_to_text) Flutter plugin
- Flutter team for the amazing framework
- Contributors and testers

---

**Made with ❤️ using Flutter**

_Don't forget to star ⭐ this repository if you found it helpful!_
