# ADR-002: Patrón de Estado — BLoC (flutter_bloc)

## Decisión
Se utiliza **BLoC (Business Logic Component)** con `flutter_bloc 9.1.1` y `bloc 9.0.0` como patrón de gestión de estado en **todos los features**. `Equatable 2.0.7` para comparación value-based de events/states.

## Alternativas Consideradas
- **Provider + ChangeNotifier** — Más simple, pero menos escalable para lógica compleja
- **Riverpod** — Tipado seguro, compile-time safety, pero curva de aprendizaje
- **GetX** — Todo en uno (estado, navegación, DI), pero acoplamiento fuerte
- **Cubit** — Variante simplificada de BLoC (sin events), pero menos trazabilidad
- **Redux / MobX** — Poco idiomático en Flutter

## Contexto Inferido del Código
- **Estructura estándar por feature**: `*_bloc.dart` + `*_event.dart` + `*_state.dart` con `part` directives
- **Estados sellados**: `sealed class AuthState {}`, `sealed class BusManagementState extends Equatable {}`
- **Event handlers**: `on<EventName>(_handler)` en constructor del Bloc
- **Streams de tiempo real**: Suscripciones a Firestore en constructor (`_listenToAuthChanges()`), limpieza en `close()`
- **Inmutabilidad**: `copyWith()` en todos los states/entities
- **Manejo de errores**: `try/catch` → `emit(ErrorState(message))` consistente
- **DI**: `BlocProvider<AuthBloc>(create: ...)` en `app_providers.dart` (orden: último, depende de usecases)
- **Ejemplos**: `AuthBloc`, `BusManagementBloc`, `TransportBloc`, `TripPlannerBloc`, `UserBloc`