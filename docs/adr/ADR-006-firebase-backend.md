# ADR-006: Backend — Firebase (Firestore, Auth, Messaging, Storage)

## Decisión
Se utiliza **Firebase** como backend completo: **Firestore** (base de datos NoSQL tiempo real), **Auth** (autenticación email/password), **Messaging** (push notifications FCM), **Storage** (archivos).

## Alternativas Consideradas
- **Supabase** — PostgreSQL, Auth, Realtime, pero menos maduro en Flutter
- **Appwrite** — Self-hosted, pero requiere infraestructura
- **Backend propio (Node/Python/Go + PostgreSQL/MongoDB)** — Control total, pero ops overhead
- **GraphQL + Hasura** — Flexible, pero complejidad adicional
- **SQLite local + sync** — Offline-first, pero sin realtime nativo

## Contexto Inferido del Código
- **Inicialización**: `FirebaseService.initialize()` en `main.dart` antes de `runApp()` con `DefaultFirebaseOptions.currentPlatform`
- **Firestore**: Colecciones `users`, `buses`, `routes`, `stops`, `trip_plans` (lowercase plural)
  - Repositorios usan `_firestore.collection('users')`, `.where()`, `.orderBy()`, `.snapshots()` para streams
  - `FieldValue.serverTimestamp()` en writes; `Timestamp` en models; `DateTime` en entities
- **Auth**: `FirebaseAuth.instance`, `signInWithEmailAndPassword`, `createUserWithEmailAndPassword`, `authStateChanges` stream
  - AuthBloc escucha `authRepository.authStateChanges` para reactividad
- **Messaging**: `FirebaseMessaging.instance`, `requestPermission()`, `onMessage` listener en `FirebaseService`
- **Storage**: `FirebaseStorage.instance` para subida de imágenes (reportes)
- **Config generada**: `lib/data/datasources/firebase_options.dart` — **no editar manualmente** (FlutterFire CLI)
- **Dependencias**: `firebase_core`, `cloud_firestore`, `firebase_auth`, `firebase_messaging`, `firebase_storage`