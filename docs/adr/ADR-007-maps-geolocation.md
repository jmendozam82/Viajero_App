# ADR-007: Mapas y Geolocalización — Google Maps SDK + Geolocator

## Decisión
Se usa **Google Maps SDK (`google_maps_flutter 2.13.1`)** como mapa principal con **Geolocator 14.0.2** para GPS nativo. `flutter_map 8.2.1` + `latlong2` como alternativa sin API key.

## Alternativas Consideradas
- **Mapbox** — Estilos personalizados, pero pricing y API key requerida
- **OpenStreetMap solo (flutter_map)** — Gratis, sin API key, pero menos features nativos
- **Apple Maps / MapKit** — Solo iOS, no multiplataforma
- **HERE Maps** — Enterprise, pricing complejo

## Contexto Inferido del Código
- **Mapa principal**: `TransportMapPage` (1131 líneas) usa `GoogleMap` widget con:
  - `initialCameraPosition`, `markers`, `polylines`, `onMapCreated`
  - Marcadores personalizados (`BitmapDescriptor.fromAssetImage`)
  - Animación de buses (`_animatedMarkers`, `_busTargetPositions`)
- **Geolocalización**: `GeolocationService` wrapper estático:
  - `_checkPermissions()`, `getCurrentLocation()`, `getLocationStream()` (distanceFilter: 10m)
  - `calculateDistance()`, `calculateETA()`, `isLocationServiceAvailable()`
- **Permisos**: `permission_handler 12.0.1` para location, notifications
- **Alternativa sin API key**: `flutter_map` + `latlong2` en dependencias (comentado como "Mapas sin necesidad de API Key")
- **Servicios de movimiento**: `BusMovementService` simula movimiento cada 10s actualizando Firestore
- **Proximidad**: `BusProximityMonitor` + `NotificationService` para alertas push