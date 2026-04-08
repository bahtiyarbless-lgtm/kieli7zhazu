# Киелі Жазу - Kazakh Bible App

A cross-platform mobile application for reading the Kazakh translation of the Holy Scriptures (Таурат пен Інжіл).

![Flutter](https://img.shields.io/badge/Flutter-3.2+-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.2+-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

## Features

### 📖 Reading Experience
- **Offline-First**: All scripture text stored locally on device
- **Multiple Themes**: Light, Dark, Sepia, and AMOLED black
- **Customizable Text**: Adjustable font size, line spacing, and font family
- **Verse Numbers**: Optional verse number display
- **Smooth Navigation**: Easy chapter and book navigation

### 🔍 Search
- **Full-Text Search**: Search across all books
- **Kazakh Morphology Support**: Handles common Kazakh suffixes
- **Search History**: Quick access to recent searches
- **Highlighted Results**: See matches in context

### 📑 Study Tools
- **Bookmarks**: Save favorite verses
- **Highlights**: Mark verses with 6 different colors
- **Personal Notes**: Add notes to any verse
- **Reading History**: Track your reading progress

### 🎨 UI/UX
- **Minimalist Design**: Reader-first, distraction-free interface
- **Smooth Animations**: Polished transitions throughout
- **Bottom Navigation**: Quick access to all features
- **Kazakh Interface**: Full Kazakh language support

## Project Structure

```
kieli_zhazu_app/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/
│   │   ├── bible_models.dart     # Bible data structures
│   │   └── user_data_models.dart # Bookmarks, notes, highlights
│   ├── providers/
│   │   ├── bible_provider.dart   # Bible data management
│   │   ├── settings_provider.dart # App settings
│   │   ├── bookmarks_provider.dart
│   │   ├── notes_provider.dart
│   │   └── reading_history_provider.dart
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── home_screen.dart
│   │   ├── reader_screen.dart    # Main reading screen
│   │   ├── books_screen.dart     # Book/chapter navigation
│   │   ├── search_screen.dart
│   │   ├── bookmarks_screen.dart
│   │   └── settings_screen.dart
│   ├── services/
│   │   └── database_service.dart # Local DB operations
│   ├── themes/
│   │   └── app_theme.dart        # Theme configurations
│   └── widgets/
│       ├── verse_widget.dart
│       ├── chapter_selector.dart
│       └── reading_settings_sheet.dart
├── assets/
│   └── data/
│       └── bible.json            # Parsed Bible data
├── scripts/
│   ├── bible_parser.py           # Basic parser
│   └── bible_parser_v2.py        # Enhanced parser
└── pubspec.yaml
```

## Getting Started

### Prerequisites
- Flutter SDK 3.2 or higher
- Dart 3.2 or higher
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/kieli_zhazu.git
cd kieli_zhazu
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
flutter run
```

### Building for Release

**Android:**
```bash
flutter build apk --release
# or for app bundle
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

## Data Processing

The source text comes from a Word document with specific formatting artifacts. The Python parser handles:

### Hyphenation Cleanup
The original document uses hard hyphens for line breaks (e.g., "кіта-бі" → "кітабі"). The parser automatically:
- Removes hyphens at line breaks
- Preserves legitimate compound words
- Handles Kazakh-specific syllable patterns

### Structure Parsing
Text is parsed into a hierarchical JSON structure:
```json
{
  "metadata": {
    "title": "Киелі Жазу",
    "language": "kk"
  },
  "books": [
    {
      "id": "gen",
      "name": "Genesis",
      "kazakh_name": "Жаратылыстың басталуы",
      "testament": "taurat",
      "chapters": [
        {
          "number": 1,
          "verses": [
            {"number": 1, "text": "Әуелде Құдай..."}
          ]
        }
      ]
    }
  ]
}
```

### Running the Parser
```bash
python scripts/bible_parser_v2.py input.txt output.json
```

## Technical Stack

| Component | Technology |
|-----------|------------|
| Framework | Flutter 3.2+ |
| State Management | Provider |
| Local Database | SQFlite |
| Key-Value Storage | SharedPreferences, Hive |
| Fonts | Google Fonts (Noto Serif/Sans) |
| Navigation | Go Router |

## Color Themes

### Light Theme
- Primary: `#1E3A5F` (Deep blue)
- Accent: `#D4AF37` (Gold)
- Background: `#FAFAFA`

### Dark Theme
- Primary: `#4A6FA5` (Light blue)
- Background: `#121212`
- Surface: `#1E1E1E`

### Sepia Theme
- Background: `#F4ECD8`
- Text: `#5D4037`

### AMOLED Theme
- Background: `#000000` (Pure black)
- Text: White with 95% opacity

## Localization

The app interface is in Kazakh (қазақша):
- Таурат = Old Testament
- Інжіл = New Testament
- Бетбелгілер = Bookmarks
- Іздеу = Search
- Баптаулар = Settings

## Bible Structure

### Old Testament (Таурат) - 39 books
From Жаратылыс (Genesis) to Малахия (Malachi)

### New Testament (Інжіл) - 27 books
From Матфей (Matthew) to Аян (Revelation)

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Bible translation: Kazakh Bible Society (2008)
- Icons: Material Design Icons
- Fonts: Google Noto fonts for Cyrillic support

## Contact

For questions or feedback, please open an issue on GitHub.

---

**Құдай сізді жарылқасын!** 🙏
