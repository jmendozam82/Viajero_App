# ADR-008: Patrón Repository — Interfaces en Domain, Impl en Data

## Decisión
**Repository Pattern** con interfaces en `domain/repositories/` (`*Repository`) e implementaciones en `data/repositories/` (`*RepositoryImpl`). Métodos CRUD + streams para tiempo real + queries específicas.

## Alternativas Consideradas
- **DAO / Data Source directo** — Acopla lógica de negocio a implementación
- **Service Layer** — Sin contrato explícito, testing difícil
- **Active Record** — Entidad conoce persistencia, viola Clean Architecture
- **GraphQL/REST client directo** — No abstrae backend

## Contexto Inferido del Código
- **Interfaces (Domain)**:
  - `UserRepository`: 12 métodos (`getCurrentUser`, `streamUser`, `updateUserStatus`, etc.)
  - `AuthRepository`: `signInWithEmailAndPassword`, `signUpWithEmailAndPassword`, `authStateChanges` stream
  - `BusRepository`: 16 métodos (CRUD + `streamActiveBuses`, `streamBusLocation`, `assignDriverToBus`, etc.)
  - `TransportRepository`: rutas, buses, paradas, streams, ETA, distancia
  - `TripPlannerRepository`: `planTrip`, `saveTripPlan`, `getSavedTrips` (stream), `deleteTripPlan`

- **Implementaciones (Data)**:
  - `UserRepositoryImpl`, `AuthRepositoryImpl`, `BusRepositoryImpl`, `TransportRepositoryImpl`, `TripPlannerRepositoryImpl`
  - Inyectan `FirebaseFirestore`, `FirebaseAuth`, otros repos
  - Conversión `Model ↔ Entity`: `toEntity()`, `fromEntity()`, `toMap()`, `fromMap()`

- **Patrón Streams**: `stream*()` retorna `Stream<List<Entity>>` o `Stream<Entity>`
  - Blocs suscriben en constructor: `_routesSubscription = transportRepository.streamActiveBusRoutes().listen(...)`
  - Limpieza en `close()`: `_routesSubscription?.cancel()`

- **Soft Delete**: `isActive: false` en lugar de delete real
  - `UserRepositoryImpl.updateUserStatus()`, `BusRepositoryImpl.deleteBus()` (aunque este usa `.delete()`)

- **DI**: `Provider<Repository>(create: (context) => RepositoryImpl(context.read<Firestore>(), ...))` en `app_providers.dart`