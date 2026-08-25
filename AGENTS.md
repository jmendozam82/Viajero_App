# AGENTS.md - Viajero App (Flutter)

## Quick Commands
```bash
# Install deps
flutter pub get

# Run app (dev)
flutter run

# Run tests
flutter test

# Run single test file
flutter test test/data/repositories/user_repository_impl_test.dart

# Analyze (lint + typecheck)
flutter analyze

# Format code
dart format .

# Build APK release
flutter build apk --release

# Generate mocks (mockito)
flutter pub run build_runner build --delete-conflicting-outputs
```

## Arquitectura

### Patrón de Estado
- **BLoC** (`flutter_bloc 9.1.1`, `bloc 9.0.0`) — patrón principal en todos los features
- **Equatable** (`^2.0.7`) — comparación value-based para states/events
- Estructura estándar: `sealed class State` / `sealed class Event` + `part` files (`*_bloc.dart` + `*_event.dart` + `*_state.dart`)
- Streams de Firebase Firestore suscritos en constructor del Bloc, limpiados en `close()`
- Estados inmutables con `copyWith()`
- Manejo de errores consistente: `try/catch` → `emit(ErrorState(message))`

### Estructura de Capas (Clean Architecture por Feature)
```
lib/
├── core/                          # Núcleo compartido
│   ├── network/firebase_service.dart
│   ├── providers/app_providers.dart      # DI centralizada (Provider)
│   ├── routes/app_router.dart            # GoRouter declarativo
│   ├── services/ (notifications, geolocation)
│   ├── widgets/
│   └── mock_data/
├── data/                          # Capa Data (implementaciones)
│   ├── repositories/ (user_repository_impl, auth_repository_impl, transport_repository_impl)
│   ├── models/ (user_model, bus_model, vehicle_model, route_model)
│   └── datasources/firebase_options.dart  # Generado por FlutterFire CLI
├── domain/                        # Capa Domain (reglas de negocio puras)
│   ├── entities/ (user_entity, route_entity, notification_preferences_entity)
│   ├── repositories/ (user_repository, auth_repository)
│   └── usecases/ (get_current_user, sign_in, sign_up, create_user, etc.)
└── features/                      # Features verticales
    ├── auth/           # Splash, Login, SignUp + AuthBloc
    ├── buses/          # CRUD buses, asignación conductores + BusManagementBloc
    ├── transport/      # Mapa tiempo real (TransportMapPage 1131 líneas) + TransportBloc
    ├── trip_planner/   # Planificador viajes + TripPlannerBloc
    ├── admin_panel/    # Dashboard, rutas, flota, reportes, usuarios
    ├── home/           # HomePage
    └── user/           # Admin usuarios + UserBloc
```

### Módulos Existentes y Relaciones
| Módulo | Pantallas Principales | BLoC | Datos Clave |
|--------|----------------------|------|-------------|
| **auth** | SplashPage, LoginPage, SignUpPage | AuthBloc | users (Firestore) |
| **buses** | BusesListPage, BusFormPage, BusDetailsPage, DriverAssignmentPage | BusManagementBloc | buses, users (drivers) |
| **transport** | TransportMapPage (mapa principal) | TransportBloc | routes, buses, stops |
| **trip_planner** | TripPlannerPage | TripPlannerBloc | trip_plans |
| **admin_panel** | AdminDashboardPage, RoutesManagementPage, FleetMonitoringPage, ReportsPage, AdminUsersPage | — | users, buses, routes |
| **home** | HomePage | — | — |
| **user** | AdminUsersPage, UsersListView, UserDetailsDialog, EditUserDialog | UserBloc | users |

**Firestore Collections**: `users`, `buses`, `routes`, `stops`, `trip_plans` (lowercase plural)

### Convenciones de Nomenclatura
| Tipo | Convención | Ejemplos |
|------|------------|----------|
| Entidades (Domain) | `*Entity` PascalCase | `UserEntity`, `BusEntity`, `RouteEntity`, `TripPlanEntity` |
| Modelos (Data) | `*Model` PascalCase | `UserModel`, `BusModel`, `VehicleModel` |
| Repositorios (Interface) | `*Repository` PascalCase | `UserRepository`, `BusRepository`, `AuthRepository` |
| Repositorios (Impl) | `*RepositoryImpl` PascalCase | `UserRepositoryImpl`, `BusRepositoryImpl` |
| Use Cases | `*UseCase` PascalCase + `execute()` | `GetCurrentUserUseCase`, `PlanTripUseCase` |
| BLoCs | `*Bloc` + `*Event` + `*State` | `AuthBloc`, `AuthEvent`, `AuthState` |
| Páginas | `*Page` PascalCase | `HomePage`, `TransportMapPage`, `BusFormPage` |
| Widgets | Descriptivo PascalCase | `BusCard`, `BusForm`, `DriverSelectionDialog` |
| Conversión Model↔Entity | `toEntity()`, `fromEntity()`, `toMap()`, `fromMap()` | En todos los models |
| Streams en repos | Sufijo `Stream*` | `streamActiveBuses()`, `streamUser()` |

### Comandos Flutter Relevantes
```bash
# Desarrollo
flutter run                    # Ejecutar en modo dev
flutter run -d <device_id>     # Dispositivo específico

# Testing
flutter test                   # Todos los tests
flutter test test/path/to/file_test.dart  # Test individual
flutter test --coverage        # Con cobertura

# Calidad de código
flutter analyze                # Lint + typecheck
dart format .                  # Formatear todo
dart format lib/features/buses # Formatear directorio específico

# Build
flutter build apk --release    # APK release
flutter build appbundle --release  # AAB para Play Store
flutter build ios --release    # iOS (requiere macOS)
flutter build web              # Web

# Dependencias
flutter pub get                # Instalar deps
flutter pub upgrade            # Actualizar deps
flutter pub outdated           # Ver deps desactualizadas

# Codegen (mockito)
flutter pub run build_runner build --delete-conflicting-outputs
flutter pub run build_runner watch --delete-conflicting-outputs  # Watch mode
```

## Architecture & Key Patterns
- **Clean Architecture** per feature: `domain/` (entities, repos, usecases) → `data/` (models, repo impl) → `presentation/` (bloc, pages, widgets)
- **State**: BLoC (`flutter_bloc 9`) for all features; `Equatable` for state/events
- **DI**: `Provider` (`MultiProvider` in `main.dart`) via `lib/core/providers/app_providers.dart` — order: Firebase → Repositories → UseCases → Blocs
- **Navigation**: `GoRouter 16` declarative in `lib/core/routes/app_router.dart` — `initialLocation: '/splash'`, path params (`/buses/:busId`)
- **Backend**: Firebase (Firestore, Auth, Messaging, Storage) — initialized in `FirebaseService.initialize()` before `runApp()`

## Critical Files to Know
| File | Purpose |
|------|---------|
| `lib/main.dart` | Entry point, Firebase init, MultiProvider, GoRouter |
| `lib/core/providers/app_providers.dart` | **All DI wiring** — add new repos/usecases/blocs here in correct order |
| `lib/core/routes/app_router.dart` | Route definitions |
| `lib/features/*/presentation/bloc/*_bloc.dart` | Feature state logic |
| `lib/features/*/domain/repositories/*_repository.dart` | Repository interfaces (domain) |
| `lib/features/*/data/repositories/*_repository_impl.dart` | Repository implementations (data) |

## Testing Notes
- Mocks in `test/helpers/mocks.dart` — manual typed mocks for `FirebaseFirestore`, `FirebaseAuth`, `User`
- Tests use `flutter_test` + `mockito` — run with `flutter test`
- No integration test suite yet

## Conventions (enforced by code, not linter)
- Entities: `*Entity` in `domain/entities/`
- Models: `*Model` in `data/models/` with `toEntity()`, `fromEntity()`, `toMap()`, `fromMap()`
- Repositories: interface `*Repository` in `domain/repositories/`, impl `*RepositoryImpl` in `data/repositories/`
- UseCases: `*UseCase` with single `execute()` method
- BLoC files: `*_bloc.dart` + `*_event.dart` + `*_state.dart` (using `part` directives)
- Firestore collections: lowercase plural (`users`, `buses`, `routes`, `stops`, `trip_plans`)
- Timestamps: `FieldValue.serverTimestamp()` on write; `Timestamp` in models; `DateTime` in entities

## Common Gotchas
1. **DI order matters** in `app_providers.dart` — Blocs must be last (depend on usecases)
2. **GoRouter has no auth guards** — AuthBloc listens to `authStateChanges` stream; UI shows/hides routes based on `userType`
3. **Soft delete pattern** — `isActive: false` instead of delete (see `UserRepositoryImpl.updateUserStatus()`, `BusRepositoryImpl.deleteBus()`)
4. **Streams for realtime** — Repositories expose `stream*()` methods returning `Stream<List<Entity>>`; Blocs subscribe in constructor, cancel in `close()`
5. **Firebase options** generated by FlutterFire CLI in `lib/data/datasources/firebase_options.dart` — don't edit manually

## Environment
- Flutter SDK ≥ 3.19, Dart ≥ 3.3 (pubspec: `sdk: ^3.9.2`)
- Firebase project required (google-services.json, GoogleService-Info.plist)
- Google Maps API key needed for `google_maps_flutter`

## Documentation
- `doc/FEATURES_DOCUMENTATION.md` — full feature spec
- `doc/API_INTEGRATION.md` — Firebase/Google Maps integration details
- `README.md` — setup, commands, project overview