# SignBridge AI

AI-powered sign language communication and learning app (Android, Flutter). Recognizes the **Arabic sign language alphabet** (31 static letter signs) live from the device camera, fully on-device, and teaches it with lessons, practice mode, and progress tracking. Arabic (RTL, default) and English UI.

## What it does

- **Live sign-to-text**: camera -> MediaPipe hand landmarks -> on-device TFLite classifier -> confidence score -> temporal smoothing -> sentence builder. Shows "Low confidence / Unrecognized" instead of inventing a translation.
- **Text-to-sign**: type an Arabic or English letter name, see the verified sign with a real reference photo.
- **Learning academy**: 11 lessons (beginner/intermediate/advanced) covering all 31 signs, including a "confusing pairs" lesson.
- **Practice mode**: shows a target sign, checks your gesture through the camera, tracks success rate.
- **Conversation mode**: type -> large text + text-to-speech; sign reply via the camera screen.
- **Vocabulary library, saved signs, progress dashboard, research/model info screen** (real measured metrics, dataset, license, limitations).
- **Privacy-first**: no account, no upload, camera frames never leave the device.

## Honest scope and limitations

- Recognizes **31 static Arabic alphabet signs only** — not words, sentences, or dynamic signs.
- Arabic sign alphabets vary by country. This model reflects the **AASL dataset** signs; it is not Egyptian Sign Language and is never presented as such.
- The 96.1% accuracy figure is measured on held-out **dataset images**, not live camera streams; real-world accuracy depends on lighting, camera, and hand position.
- Not a replacement for professional sign-language interpretation.

## Tech

Flutter (Dart), `camera`, `hand_landmarker` (MediaPipe Hand Landmarker, MIT), `tflite_flutter`, `flutter_tts`, `shared_preferences`. No backend, no paid services, works offline.

## Repo layout

- `lib/` — app code (screens, services, content, l10n)
- `assets/models/` — `arsl_classifier.tflite` (76 KB) + `labels.json`
- `assets/data/metrics.json` — measured evaluation results
- `assets/signs/` — one reference photo per sign (from AASL, CC BY-SA 4.0, see attribution)
- `training/` — landmark extraction + training + evaluation code (reproducible)
- `docs/` — dataset, methodology, privacy, user guide

## Build

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

CI runs analyze + tests on every push. The release APK is built and attached to GitHub Releases only when the app is complete (per project owner's instruction).
