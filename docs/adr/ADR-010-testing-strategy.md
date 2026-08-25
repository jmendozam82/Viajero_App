# ADR-010: Testing — flutter_test + Mockito (Mocks Manuales)

## Decisión
Testing unitario con **flutter_test** + **Mockito 5.5.1**. Mocks **manuales tipados** en `test/helpers/mocks.dart` (no codegen `@GenerateMocks`). `build_runner` disponible para codegen si se migra.

## Alternativas Consideradas
- **Mockito con @GenerateMocks + build_runner** — Codegen automático, pero requiere build step
- **Mocktail** — API moderna sin codegen, pero menos maduro
- **Integration tests (flutter_driver / integration_test)** — E2E real, pero lento, requiere dispositivo
- **Unit tests solo con fakes** — Sin mocking framework, boilerplate alto

## Contexto Inferido del Código
- **Config**: `dev_dependencies: flutter_test (sdk), mockito, build_runner, flutter_lints`
- **Mocks manuales**: `test/helpers/mocks.dart` — 148 líneas
  - `MockFirebaseFirestore extends Mock implements FirebaseFirestore`
  - `MockFirebaseAuth extends Mock implements FirebaseAuth`
  - `MockCollectionReference`, `MockDocumentReference`, `MockDocumentSnapshot` — tipados con generics `Map<String, dynamic>`
  - `MockUser extends Mock implements User` — stubs para `uid`, `email`, `displayName`, etc.

- **Tests existentes** (4 archivos):
  - `test/data/repositories/user_repository_impl_test.dart` — 4 tests (get by id, not found, current user, no auth)
  - `test/data/models/user_model_test.dart`
  - `test/domain/usecases/get_user_by_id_usecase_test.dart`
  - `test/core/providers/app_providers_test.dart`

- **Patrón de test**:
  ```dart
  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    when(mockFirestore.collection('users')).thenReturn(mockCollection);
    when(mockCollection.doc(any)).thenReturn(mockDocument);
  });

  test('Should get user by id successfully', () async {
    when(mockDocument.get()).thenAnswer((_) async => mockDocumentSnapshot);
    when(mockDocumentSnapshot.exists).thenReturn(true);
    when(mockDocumentSnapshot.data()).thenReturn(userData);
    final user = await userRepository.getUserById('test123');
    expect(user.uid, 'test123');
  });
  ```

- **Comandos**:
  - `flutter test` — todos
  - `flutter test test/path/to/file_test.dart` — individual
  - `flutter test --coverage` — con cobertura
  - `flutter pub run build_runner build --delete-conflicting-outputs` — si se usa codegen

- **Gaps**: No hay integration tests, no hay golden/widget tests, cobertura parcial