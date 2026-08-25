# ADR-001: Elección de Flutter como Framework

## Decisión
Se utiliza **Flutter 3.19+** con **Dart 3.3+** como framework principal para desarrollo multiplataforma.

## Alternativas Consideradas
- **React Native** — JavaScript/TypeScript, ecosistema amplio, pero bridge nativo
- **Xamarin / .NET MAUI** — C#, integración Microsoft, pero menos maduro para móvil
- **Desarrollo nativo (Kotlin/Swift)** — Máximo rendimiento, pero duplicación de código
- **Ionic / Capacitor** — Web technologies, pero rendimiento inferior

## Contexto Inferido del Código
- `pubspec.yaml`: `environment.sdk: ^3.9.2`, dependencias Flutter SDK
- `main.dart`: `WidgetsFlutterBinding.ensureInitialized()`, `MaterialApp.router`
- Estructura de plataformas: `android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/` — build nativo multiplataforma
- `README.md`: "Flutter 3.19 - Framework principal", "Dart 3.3 - Lenguaje de programación"
- Uso de widgets Material (`MaterialApp`, `Scaffold`, `AppBar`, `FloatingActionButton`)
- `google_maps_flutter` y `flutter_map` para renderizado de mapas nativos