# ADR-004: Estructura de Carpetas — Clean Architecture por Feature

## Decisión
Se adopta **Clean Architecture** organizada por **features verticales** con 3 capas bien definidas: Domain → Data → Presentation.

## Alternativas Consideradas
- **Layer-first (horizontal)**: `lib/domain/`, `lib/data/`, `lib/presentation/` — acopla features no relacionadas
- **Feature-first sin capas**: Todo en `lib/features/auth/` — mezcla responsabilidades
- **MVVM tradicional**: ViewModel + Repository — menos separación de dominio
- **Monolito plano**: Sin estructura clara — no escala

## Contexto Inferido del Código
```
lib/
├── core/                          # Núcleo compartido (cross-cutting)
│   ├── network/firebase_service.dart
│   ├── providers/app_providers.dart      # DI centralizada
│   ├── routes/app_router.dart            # GoRouter
│   ├── services/ (notifications, geolocation)
│   ├── widgets/
│   └── mock_data/
├── data/                          # Capa Data (implementaciones)
│   ├── repositories/ (user_repository_impl, auth_repository_impl, transport_repository_impl)
│   ├── models/ (user_model, bus_model, vehicle_model, route_model)
│   └── datasources/firebase_options.dart  # Generado por FlutterFire CLI
├── domain/                        # Capa Domain (reglas puras)
│   ├── entities/ (user_entity, route_entity, notification_preferences_entity)
│   ├── repositories/ (user_repository, auth_repository)
│   └── usecases/ (get_current_user, sign_in, sign_up, create_user, etc.)
└── features/                      # Features verticales (cada una con sus 3 capas)
    ├── auth/
    │   ├── domain/ (repositories, entities implícitas)
    │   ├── data/ (repositories impl)
    │   └── presentation/ (bloc, pages, widgets)
    ├── buses/     # domain/entities, domain/repositories, domain/usecases, data/, presentation/
    ├── transport/ # domain/entities, domain/repositories, data/, presentation/
    ├── trip_planner/ # domain/entities, domain/repositories, domain/usecases, data/, presentation/
    ├── admin_panel/  # presentation/pages (sin BLoC propio, usa repos directamente)
    ├── home/         # presentation/pages
    └── user/         # presentation/pages + bloc
```

**Reglas de dependencia** (enforced by code):
- Domain **no depende** de Data ni Presentation
- Data **depende** de Domain (implementa interfaces)
- Presentation **depende** de Domain (usecases, entities) y Data (models para conversión)
- Core es independiente, usado por todos