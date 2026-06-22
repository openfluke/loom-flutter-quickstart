# loom-flutter-quickstart

Interactive Flutter app that demos **Loom** through the published [`welvet`](https://pub.dev/packages/welvet) package (CPU paths). Each screen runs a real FFI call against `libwelvet` and shows logs + pass/fail.

**License:** Apache-2.0 (see [LICENSE](LICENSE)).

Clone this repo and run — no monorepo path dependencies.

## What’s inside

| Category | Examples |
|----------|----------|
| System | Version, native load status, C-ABI methods manifest |
| Forward | Dense stack, MHA, sequential vs polymorphic, volumetric grid |
| Training (CPU) | Morph dtypes, `LoomTrain`, backward polymorphic, SC vs MC |
| Mesh | Step clock, mesh backward, apply gradients |
| Persistence | JSON wire + `.entity` checkpoint roundtrip |
| DNA & meta | Compare/splice DNA, blueprint, NEAT/tween defaults, telemetry |
| Layer types | Quick forward for Dense, MHA, CNN, RNN, SwiGLU, Embedding, Residual |
| Full suites | Seven-layer CPU suite per layer type (Float32) |

GPU training and on-device LLM inference are **not** exercised here (GPU train is still flaky; LLM needs a local model snapshot).

## Requirements

- Flutter 3.22+ (Dart 3.11+)
- Desktop: macOS, Linux, or Windows (`welvet` pub.dev slice ships desktop natives)

## Run

```bash
git clone https://github.com/openfluke/loom-flutter-quickstart.git
cd loom-flutter-quickstart
flutter pub get
flutter run -d macos   # or linux / windows
```

Smoke test (no UI):

```bash
flutter test
```

## Related

- [`welvet` on pub.dev](https://pub.dev/packages/welvet)
- [endgame](https://github.com/openfluke/endgame) monorepo — `loom/welvet/dart` source
