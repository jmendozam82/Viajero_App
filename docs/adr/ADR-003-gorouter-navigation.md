# ADR-003: Navegación — GoRouter 16 (Declarativa)

## Decisión
Se utiliza **GoRouter 16.2.1** para navegación declarativa con rutas definidas en `lib/core/routes/app_router.dart`.

## Alternativas Consideradas
- **Navigator 2.0 (Router API nativo)** — Bajo nivel, verboso, boilerplate
- **AutoRoute** — Code generation, anotaciones, pero dependencia extra
- **Fluro / Routemaster** — Menos mantenidos, menos integración Flutter
- **Navigator 1.0 (push/pop imperativo)** — No soporta deep links, URLs

## Contexto Inferido del Código
- **Archivo central**: `lib/core/routes/app_router.dart` — `static final GoRouter router`
- **Rutas declaradas**: `GoRoute(path, builder/pageBuilder)` con `initialLocation: '/splash'`
- **Parámetros de ruta**: `/buses/:busId` → `state.pathParameters['busId']`
- **Transiciones**: `pageBuilder` retorna `MaterialPage(key: state.pageKey, child: ...)`
- **Error handling**: `errorBuilder` para rutas no encontradas
- **Navegación en UI**: `context.go('/home')`, `context.push('/trip-planner')`, `GoRouter.of(context).go('/home')`
- **Sin guards de auth en router**: AuthBloc maneja estado global via `authStateChanges` stream; UI condicional muestra/oculta opciones según `userType`
- **Integración**: `routerConfig: AppRouter.router` en `MaterialApp.router` (`main.dart`)