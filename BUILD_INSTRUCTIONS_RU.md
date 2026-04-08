# 📱 Киелі Жазу — Инструкция по сборке APK

## Быстрая сборка (3 шага)

### 1️⃣ Установите Flutter

**Windows:**
```powershell
# Скачайте Flutter SDK
# https://docs.flutter.dev/get-started/install/windows

# Распакуйте в C:\flutter
# Добавьте C:\flutter\bin в PATH
```

**macOS:**
```bash
brew install flutter
```

**Linux:**
```bash
sudo snap install flutter --classic
```

### 2️⃣ Проверьте установку

```bash
flutter doctor
```

Убедитесь, что "Flutter" и "Android toolchain" отмечены ✓

### 3️⃣ Соберите APK

**Windows:**
```
Дважды кликните: build_apk.bat
```

**macOS/Linux:**
```bash
chmod +x build_apk.sh
./build_apk.sh
```

---

## 📲 Установка на телефон

1. Скопируйте `kieli_zhazu.apk` на телефон
2. Откройте файл на телефоне
3. Разрешите установку из неизвестных источников
4. Нажмите "Установить"

---

## 🔧 Ручная сборка (альтернатива)

```bash
# Перейдите в папку проекта
cd kieli_zhazu_app

# Установите зависимости
flutter pub get

# Сгенерируйте иконки
flutter pub run flutter_launcher_icons

# Соберите APK
flutter build apk --release

# APK будет здесь:
# build/app/outputs/flutter-apk/app-release.apk
```

---

## 🎨 Иконка приложения

Иконка уже настроена и включает:
- ✅ Adaptive icons для Android 8.0+
- ✅ Legacy icons для старых версий
- ✅ Play Store icon (512x512)

Чтобы изменить иконку:
1. Замените `assets/icons/icon_1024.png`
2. Запустите: `flutter pub run flutter_launcher_icons`

---

## 📋 Требования

| Компонент | Версия |
|-----------|--------|
| Flutter SDK | 3.2.0+ |
| Dart SDK | 3.2.0+ |
| Android SDK | API 21+ |
| Java JDK | 11+ |

---

## ❓ Частые проблемы

**"Flutter not found"**
→ Добавьте Flutter в PATH

**"Android SDK not found"**
→ Установите Android Studio или запустите:
```bash
flutter doctor --android-licenses
```

**"Gradle build failed"**
→ Попробуйте:
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk
```

---

## 📞 Поддержка

Если возникли проблемы, создайте issue на GitHub с:
- Вывод команды `flutter doctor`
- Сообщение об ошибке
- Версия ОС

---

**Құдай сізді жарылқасын!** 🙏
