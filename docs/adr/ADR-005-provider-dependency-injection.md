# ADR-005: Inyección de Dependencias — Provider (MultiProvider)

## Decisión
Se usa **Provider 6.1.5+1** con `MultiProvider` en `main.dart` para inyección de dependencias, cableado centralizado en `lib/core/providers/app_providers.dart`.

## Alternativas Consideradas
- **GetIt / service_locator** — Service locator pattern, pero runtime resolution
- **Riverpod** — Compile-time safety, pero requiere migración de Provider
- **InheritedWidget manual** — Verboso, boilerplate
- **BLoC solo** — Sin DI para repos/usecases, acopla creación

## Contexto Inferido del Código
- **Archivo único de wiring**: `lib/core/providers/app_providers.dart` — `static List<SingleChildWidget> get providers`
- **Orden estricto comentado**:
  1. Firebase providers (`FirebaseFirestore`, `FirebaseAuth`)
  2. Repositories (`UserRepository`, `AuthRepository`, `TransportRepository`, `BusRepository`, `TripPlannerRepository`)
  3. Use Cases (todos los `*UseCase` — **antes de Blocs**)
  4. Blocs (`AuthBloc`, `TransportBloc`, `TripPlannerBloc`, `BusManagementBloc`) — **último**
- **Comentarios en código**: `// ========== BLOCS (Cuarto - ÚLTIMO) ==========`, `// ¡DEBEN estar ANTES del Bloc!`
- **Factory functions**: `create: (context) => RepositorioImpl(context.read<FirebaseFirestore>(), ...)`
- **Uso en main.dart**: `MultiProvider(providers: AppProviders.providers, child: MaterialApp.router(...))`
- **Consumo**: `context.read<AuthRepository>()`, `context.watch<AuthBloc>()`