# Spec: Transport Module (Mapa de Transporte en Tiempo Real)

---

## 1. Comportamiento Actual (Según Código Existente)

### 1.1 Arquitectura Actual

```
lib/features/transport/
├── domain/
│   ├── entities/
│   │   ├── route_entity.dart
│   │   ├── bus_entity.dart
│   │   └── bus_stop_entity.dart
│   └── repositories/
│       ├── transport_repository.dart
│       └── bus_proximity_monitor.dart
├── data/
│   ├── repositories/
│   │   └── transport_repository_impl.dart (516 líneas)
│   ├── services/
│   │   └── bus_movement_service.dart (simulación movimiento)
│   └── mock_data/
│       └── mock_transport_data.dart
└── presentation/
    ├── pages/
    │   └── transport_map_page.dart (1,131 líneas)  ← PROBLEMA CRÍTICO
    ├── widgets/
    │   └── slider_list_tile.dart
    └── bloc/
        ├── transport_bloc.dart (515 líneas)
        ├── transport_event.dart
        └── transport_state.dart
```

### 1.2 Flujo de Datos Actual

```
Firestore (collections: bus_routes, buses, bus_stops)
    ↓
TransportRepositoryImpl (streams + queries)
    ↓
TransportBloc (suscribe streams en constructor, 17 event handlers)
    ↓
TransportMapPage (StatefulWidget, 1,131 líneas)
    ├── GoogleMap widget (markers, polylines)
    ├── Estado local: _markers, _polylines, _animatedMarkers, _busTargetPositions
    ├── 30+ métodos privados (_showBusInfoModal, _calculateRouteETA, _animateBusMovement...)
    ├── Manejo de modals, notificaciones, geolocalización, animaciones
    └── Crea BlocProvider DUPLICADO (línea 223) → TransportBloc ya existe en app_providers
```

### 1.3 Funcionalidades Implementadas

| Funcionalidad | Implementación | Estado |
|---------------|----------------|--------|
| Mapa base Google Maps | `GoogleMap` widget con camera inicial Managua | ✅ Funciona |
| Marcadores buses tiempo real | `_updateMarkers()` + `_animateBusMovement()` + streams | ✅ Funciona |
| Polylines rutas | `_updatePolylines()` desde `state.routes` | ✅ Funciona |
| Marcadores paradas | `_updateMarkers()` para busStops | ✅ Funciona |
| Geolocalización usuario | `TransportBloc` + `GeolocationService` + permisos | ✅ Funciona |
| Búsqueda paradas cercanas | `_findNearbyStops()` → `findNearbyBusStops()` | ✅ Funciona |
| Cálculo ETA básico | `calculateBusETA()` (velocidad fija 20 km/h) | ⚠️ Básico |
| Selección bus/parada/ruta | Events `TransportBusSelected`, `TransportBusStopSelected`, `TransportRouteSelected` | ✅ Funciona |
| Modales info bus/parada/ruta | 6+ métodos `_show*Modal()` | ✅ Funciona |
| Notificaciones proximidad | `BusProximityMonitor` + `NotificationService` + timer 30s | ⚠️ Parcial |
| Simulación movimiento buses | `BusMovementService` cada 10s actualiza Firestore | ✅ Solo dev |
| Datos mock desarrollo | `MockDataService.createMockTransportData()` en `initState` | ✅ Solo dev |

### 1.4 Eventos del Bloc (17 handlers)

```
TransportMapLoaded → _onMapLoaded
TransportLocationUpdated → _onLocationUpdated
TransportRoutesRequested → _onRoutesRequested
TransportBusesRequested → _onBusesRequested
TransportBusStopsRequested → _onBusStopsRequested
TransportRouteSelected → _onRouteSelected
TransportBusSelected → _onBusSelected
TransportBusStopSelected → _onBusStopSelected
TransportUserLocationRequested → _onUserLocationRequested
TransportLocationPermissionRequested → _onLocationPermissionRequested
TransportNearbyBusStopsRequested → _onNearbyBusStopsRequested
TransportUserLocationUpdated → _onUserLocationUpdated
TransportRoutesForStopRequested → _onRoutesForStopRequested
TransportRouteETARequested → _onRouteETARequested
TransportRouteDetailsRequested → _onRouteDetailsRequested
TransportResetDialogState → _onResetDialogState
TransportStopETAsRequested → _onStopETAsRequested
TransportBusesUpdated / RoutesUpdated / BusStopsUpdated → handlers internos
```

### 1.5 Streams Tiempo Real (3 suscripciones en Bloc)

```dart
_streamActiveBusRoutes()  → _routesSubscription
_streamActiveBuses()      → _busesSubscription  
_streamActiveBusStops()   → _busStopsSubscription
// Limpiados en close()
```

---

## 2. Problemas Detectados (Diagnóstico)

### 🔴 CRÍTICO - Impacto Alto

| # | Problema | Evidencia | Consecuencia |
|---|----------|-----------|--------------|
| 1 | **God Widget**: `TransportMapPage` = 1,131 líneas | Archivo único con UI + lógica + estado + animaciones | Imposible testear, mantener, debuggear |
| 2 | **BlocProvider duplicado** | Línea 223-226 crea `BlocProvider<TransportBloc>` | **Dos instancias** de TransportBloc → estado desincronizado, memory leak |
| 3 | **Métodos UnimplementedError en repo** | `transport_repository_impl.dart:428,488,493` | Crash runtime si se invocan |
| 4 | **Cero tests** | `test/` no tiene archivos para transport | Sin regresión, refactor riesgoso |
| 5 | **Dependencias Firebase desactualizadas** | `firebase_core 4.1.0 → 4.14.0`, `cloud_firestore 6.0.1 → 6.9.0` | Breaking changes acumulados, vulnerabilidades |

### 🟡 IMPACTO MEDIO

| # | Problema | Evidencia |
|---|----------|-----------|
| 6 | **Estado duplicado**: Bloc state + widget state local | `_markers`, `_polylines`, `_animatedMarkers`, `_busTargetPositions`, `_userLocation`, `_notificationPrefs` |
| 7 | **Colecciones Firestore inconsistentes** | `bus_routes` / `bus_stops` vs convención `routes` / `stops` |
| 7 | **Lógica ETA hardcodeada** | `calculateBusETA` usa 20 km/h fijo, no considera tráfico, ruta real |
| 8 | **Mapeo duplicado** | `_parseCoordinates`, `_parseLatLng` en repo; `GeolocationService` tiene lo mismo |
| 9 | **Error handling inconsistente** | `throw Exception('Error...')` vs `AppException` hierarchy inexistente |
| 10 | **Constantes hardcodeadas** | Coords Managua, zoom levels, speeds, radio búsquedas dispersos |

### 🟢 IMPACTO BAJO

| # | Problema |
|---|----------|
| 11 | `print()` vs `debugPrint()` mezclado |
| 12 | Comentarios `// TODO:`, `// Podríamos agregar...` en código productivo |
| 13 | Nombres eventos inconsistentes (`TransportMapLoaded` vs `LoadBusesEvent` en buses) |
| 14 | `UserEntity.fromMap` castea `Timestamp` sin null-safety |

---

## 3. Comportamiento Esperado (Post-Mejoras)

### 3.1 Nueva Estructura de Archivos

```
lib/features/transport/
├── domain/
│   ├── entities/ (sin cambios)
│   ├── repositories/
│   │   ├── transport_repository.dart (interfaz limpia)
│   │   └── bus_proximity_monitor.dart
│   ├── usecases/  ← NUEVO: extraer lógica de Bloc
│   │   ├── get_active_routes_usecase.dart
│   │   ├── get_active_buses_usecase.dart
│   │   ├── get_active_bus_stops_usecase.dart
│   │   ├── calculate_eta_usecase.dart
│   │   ├── find_nearby_stops_usecase.dart
│   │   └── get_routes_for_stop_usecase.dart
│   └── services/  ← NUEVO: lógica pura sin Firebase
│       ├── eta_calculator.dart
│       └── distance_calculator.dart
├── data/
│   ├── repositories/
│   │   └── transport_repository_impl.dart (solo implementación, sin UnimplementedError)
│   ├── services/
│   │   └── bus_movement_service.dart
│   └── mock_data/
│       └── mock_transport_data.dart
├── presentation/
    ├── pages/
    │   └── transport_map_page.dart (← ~200 líneas, solo UI + Bloc binding)
    ├── widgets/  ← NUEVOS: componentes extraídos
    │   ├── map/
    │   │   ├── transport_map.dart (GoogleMap wrapper)
    │   │   ├── bus_marker.dart
    │   │   ├── bus_stop_marker.dart
    │   │   ├── route_polyline.dart
    │   │   ├── user_location_marker.dart
    │   │   └── animated_bus_marker.dart
    │   ├── modals/
    │   │   ├── bus_info_modal.dart
    │   │   ├── bus_stop_info_modal.dart
    │   │   ├── route_info_modal.dart
    │   │   ├── route_details_dialog.dart
    │   │   ├── nearby_stops_modal.dart
    │   │   └── notification_settings_modal.dart
    │   └── controls/
    │       ├── map_controls.dart (FABs: my_location, nearby_stops)
    │       └── map_layers_control.dart
    └── bloc/
        ├── transport_bloc.dart (← ~200 líneas, solo orquestación)
        ├── transport_event.dart
        └── transport_state.dart
```

### 3.2 Separación de Responsabilidades

| Componente | Responsabilidad |
|------------|-----------------|
| **TransportBloc** | Orquestación: eventos → use cases → emit states. Cero lógica de UI, mapas, animaciones |
| **Use Cases** | Lógica de negocio pura: coordinar repos, calcular ETA, filtrar, transformar |
| **TransportRepositoryImpl** | Solo acceso a datos: queries Firestore, mapping Model↔Entity, streams |
| **Domain Services** | Cálculos puros: ETA con tráfico, distancia Haversine, interpolación coordenadas |
| **TransportMapPage** | Solo: `BlocConsumer` + `GoogleMap` + composición de widgets |
| **Map Widgets** | Renderizado: markers, polylines, animaciones, clustering |
| **Modal Widgets** | UI de modales: bus info, stop info, route details, settings |

### 3.3 Estado Unificado (Single Source of Truth)

```dart
// TransportState contiene TODO lo necesario para renderizar mapa
class TransportMapState extends Equatable {
  final CameraPosition cameraPosition;
  final List<RouteEntity> routes;
  final List<BusEntity> buses;
  final List<BusStopEntity> busStops;
  final LatLng? userLocation;
  final String? selectedRouteId;
  final String? selectedBusId;
  final String? selectedBusStopId;
  final List<BusStopEntity> nearbyBusStops;
  final Map<String, Duration> stopETAs;  // routeId → ETA
  final bool isLoading;
  final String? errorMessage;
  final bool hasLocationPermission;
  final bool showRouteDetailsDialog;
  final RouteEntity? dialogRoute;
  final BusStopEntity? dialogBusStop;
  final Duration? dialogETA;
  final double? dialogDistance;
  
  // NO más: _markers, _polylines, _animatedMarkers en widget
}
```

**Widgets leen de `state` y construyen markers/polylines en `build()`** (o memoizan con `BlocSelector`).

### 3.4 ETA Mejorado (Domain Service)

```dart
// domain/services/eta_calculator.dart
class ETACalculator {
  // Considera: distancia real por ruta (no euclidiana), 
  // velocidad histórica por tramo, tráfico, horarios
  Future<Duration> calculate({
    required BusEntity bus,
    required BusStopEntity stop,
    required RouteEntity route,
    TrafficData? traffic,
  });
}
```

### 3.5 Tests Requeridos (Mínimo Viable)

| Archivo | Tests |
|---------|-------|
| `transport_bloc_test.dart` | 8+ tests: carga inicial, streams, selección, ETA, errores |
| `transport_repository_impl_test.dart` | 10+ tests: queries, streams, mapping, ETA calculation |
| `eta_calculator_test.dart` | 6+ tests: distancia, velocidad, tráfico, edge cases |
| `transport_map_page_test.dart` | 4+ tests widget: render markers, modals, FABs |
| `get_routes_for_stop_usecase_test.dart` | 3+ tests |

### 3.4 Migración Colecciones Firestore

| Actual | Objetivo | Estrategia |
|--------|----------|------------|
| `bus_routes` | `routes` | Script migración + alias temporal en repo |
| `bus_stops` | `stops` | Script migración + alias temporal en repo |

### 3.5 Constantes Centralizadas

```dart
// core/constants/transport_constants.dart
class TransportConstants {
  static const LatLng managuaCenter = LatLng(12.136389, -86.251389);
  static const double defaultZoom = 12.0;
  static const double detailZoom = 15.0;
  static const double stopDetailZoom = 16.0;
  static const double defaultBusSpeedKmh = 25.0;
  static const double nearbyStopsRadiusKm = 1.0;
  static const int proximityCheckIntervalSeconds = 30;
  static const int busMovementSimulationIntervalSeconds = 10;
}
```

### 3.6 Error Handling Unificado

```dart
// core/exceptions/app_exceptions.dart
sealed class AppException implements Exception {
  final String message;
  final String? code;
  const AppException(this.message, [this.code]);
}

class RepositoryException extends AppException { ... }
class NetworkException extends AppException { ... }
class PermissionException extends AppException { ... }
class NotFoundException extends AppException { ... }

// En repos:
throw RepositoryException('Error obteniendo buses', code: 'BUSES_QUERY_FAILED');
```

---

## 4. Plan de Migración (Fases)

### Fase 1: Estabilización (P0 - Bloqueante)
- [ ] Eliminar `BlocProvider` duplicado en `TransportMapPage`
- [ ] Implementar/remover métodos `UnimplementedError` en `TransportRepositoryImpl`
- [ ] Actualizar dependencias Firebase + `go_router` + `google_maps_flutter` (test exhaustivo)

### Fase 2: Extracción de Use Cases (P0)
- [ ] Crear `domain/usecases/` para transport
- [ ] Mover lógica de Bloc a Use Cases (7 casos)
- [ ] Tests de Use Cases

### Fase 3: Domain Services (P1)
- [ ] `ETACalculator` con algoritmo real
- [ ] `DistanceCalculator` (Haversine, ruta real)
- [ ] Tests unitarios

### Fase 4: Widgets Extracción (P1)
- [ ] `transport_map.dart` (GoogleMap wrapper)
- [ ] `bus_marker.dart`, `bus_stop_marker.dart`, `route_polyline.dart`
- [ ] `animated_bus_marker.dart`
- [ ] Modal widgets (6 archivos)
- [ ] Tests widget

### Fase 5: Bloc Slimming (P1)
- [ ] Reducir `TransportBloc` a ~200 líneas
- [ ] Estado unificado en `TransportState`
- [ ] Tests de Bloc

### Fase 6: Limpieza (P2)
- [ ] Migrar colecciones Firestore
- [ ] Centralizar constantes
- [ ] Unificar error handling
- [ ] Reemplazar mocks manuales con `@GenerateMocks`

---

## 5. Criterios de Aceptación (Definition of Done)

- [ ] `TransportMapPage` < 300 líneas
- [ ] `TransportBloc` < 250 líneas
- [ ] 0 métodos `UnimplementedError`
- [ ] Cobertura tests ≥ 80% en domain/data del módulo transport
- [ ] `flutter analyze` = 0 issues
- [ ] `flutter test` = all pass
- [ ] Mapa renderiza 50+ buses/paradas sin jank (60fps)
- [ ] ETA precision ±2 min en condiciones normales
- [ ] No memory leaks en navegación repetida (push/pop map)

---

## 6. Referencias

- **Archivos actuales**: Ver sección 1.1
- **ADRs relacionados**: ADR-002 (BLoC), ADR-003 (GoRouter), ADR-004 (Clean Arch), ADR-006 (Firebase), ADR-007 (Maps), ADR-008 (Repository), ADR-009 (Use Cases)
- **Diagnóstico completo**: Ver reporte diagnóstico técnico