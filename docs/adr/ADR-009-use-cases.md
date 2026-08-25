# ADR-009: Use Cases — Single Responsibility con execute()

## Decisión
**Use Cases** (Casos de Uso) como clases dedicadas en `domain/usecases/` o `features/*/domain/usecases/` con un único método público `execute()` que orquesta repositorios.

## Alternativas Consideradas
- **Lógica en BLoC directo** — Acopla presentación a datos, testing difícil
- **Service classes** — Granularidad variable, sin contrato uniforme
- **Repository methods directos** — Repositorios crecen con lógica de negocio
- **Controller/Presenter** — Patrón MVC/MVP, menos idiomático en Flutter/BLoC

## Contexto Inferido del Código
- **Naming**: `*UseCase` PascalCase — `GetCurrentUserUseCase`, `PlanTripUseCase`, `AssignDriverUseCase`
- **Single method**: `Future<T> execute(params)` — parámetros simples o objeto
- **Ubicación**:
  - Cross-cutting: `lib/domain/usecases/` (auth, user genérico)
  - Por feature: `lib/features/buses/domain/usecases/` (7 use cases), `lib/features/trip_planner/domain/usecases/` (4 use cases)

- **Ejemplos**:
  ```dart
  // lib/domain/usecases/get_current_user_usecase.dart
  class GetCurrentUserUseCase {
    final UserRepository userRepository;
    GetCurrentUserUseCase({required this.userRepository});
    Future<UserEntity> execute() async => await userRepository.getCurrentUser();
  }

  // lib/features/buses/domain/usecases/assign_driver_usecase.dart
  class AssignDriverUseCase {
    final BusRepository busRepository;
    final UserRepository userRepository;
    AssignDriverUseCase(this.busRepository, this.userRepository);
    Future<void> execute(String busId, String driverId) async {
      await busRepository.assignDriverToBus(busId, driverId);
    }
  }
  ```

- **DI**: Registrados en `app_providers.dart` **antes de Blocs**
  ```dart
  Provider<AssignDriverUseCase>(create: (context) => AssignDriverUseCase(
    context.read<BusRepository>(),
    context.read<UserRepository>(),
  )),
  ```

- **Uso en Blocs**: Inyectados en constructor, llamados en event handlers
  ```dart
  final AssignDriverUseCase _assignDriverUseCase;
  // ...
  await _assignDriverUseCase.execute(event.busId, event.driverId);
  ```