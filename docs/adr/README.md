# Índice de ADRs — Viajero App

| ADR | Título | Decisión Clave |
|-----|--------|----------------|
| [ADR-001](ADR-001-flutter-framework.md) | Framework | Flutter 3.19 + Dart 3.3 (multiplataforma nativo) |
| [ADR-002](ADR-002-bloc-state-management.md) | Estado | BLoC (`flutter_bloc 9`) + Equatable en todos los features |
| [ADR-003](ADR-003-gorouter-navigation.md) | Navegación | GoRouter 16 declarativo, sin auth guards en router |
| [ADR-004](ADR-004-clean-architecture-structure.md) | Estructura | Clean Architecture por feature (Domain→Data→Presentation) |
| [ADR-005](ADR-005-provider-dependency-injection.md) | DI | Provider `MultiProvider` con orden estricto en `app_providers.dart` |
| [ADR-006](ADR-006-firebase-backend.md) | Backend | Firebase (Firestore, Auth, Messaging, Storage) |
| [ADR-007](ADR-007-maps-geolocation.md) | Mapas/GPS | Google Maps SDK + Geolocator; flutter_map como fallback |
| [ADR-008](ADR-008-repository-pattern.md) | Repositories | Interfaces en Domain, Impl en Data, streams para realtime |
| [ADR-009](ADR-009-use-cases.md) | Use Cases | Clases `*UseCase` con `execute()` único, inyectadas en Blocs |
| [ADR-010](ADR-010-testing-strategy.md) | Testing | flutter_test + Mockito mocks manuales en `test/helpers/mocks.dart` |

---

## Plantilla para nuevos ADRs

```markdown
# ADR-XXX: Título

## Decisión
Qué se decidió.

## Alternativas Consideradas
- Opción A — Pros/Contras
- Opción B — Pros/Contras

## Contexto Inferido del Código
Evidencia concreta del codebase (archivos, patrones, dependencias, configuración).
```