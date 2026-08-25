import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:Viajeros/domain/usecases/get_user_by_id_usecase.dart';
import 'package:Viajeros/domain/repositories/user_repository.dart';
import 'package:Viajeros/domain/entities/user_entity.dart';

class MockUserRepository extends Mock implements UserRepository {
  @override
  Future<UserEntity> getUserById(String userId) {
    return super.noSuchMethod(
      Invocation.method(#getUserById, [userId]),
      returnValue: Future.value(UserEntity.empty()),
      returnValueForMissingStub: Future.value(UserEntity.empty()),
    ) as Future<UserEntity>;
  }

  @override
  Future<UserEntity> getCurrentUser() => throw UnimplementedError();

  @override
  Future<void> createUser(UserEntity user) => throw UnimplementedError();

  @override
  Future<void> updateUser(UserEntity user) => throw UnimplementedError();

  @override
  Future<void> deleteUser(String userId) => throw UnimplementedError();

  @override
  Future<void> updateUserFcmToken(String userId, String fcmToken) => throw UnimplementedError();

  @override
  Future<List<UserEntity>> getUsersByType(String userType) => throw UnimplementedError();

  @override
  Stream<UserEntity> streamUser(String userId) => throw UnimplementedError();

  @override
  Future<bool> userExists(String userId) => throw UnimplementedError();

  @override
  Future<List<UserEntity>> getAllUsers() => throw UnimplementedError();

  @override
  Future<void> updateUserRole(String userId, String newRole) => throw UnimplementedError();

  @override
  Future<void> updateUserStatus(String userId, bool isActive) => throw UnimplementedError();
}

void main() {
  late GetUserByIdUseCase getUserByIdUseCase;
  late MockUserRepository mockUserRepository;

  setUp(() {
    mockUserRepository = MockUserRepository();
    getUserByIdUseCase = GetUserByIdUseCase(userRepository: mockUserRepository);
  });

  test('Should get user by id from repository', () async {
    // Arrange
    final userEntity = UserEntity(
      uid: 'test123',
      email: 'test@example.com',
      displayName: 'Test User',
      userType: 'passenger',
      phoneNumber: null,
      photoURL: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      fcmToken: null,
      preferences: {},
      isActive: true,
    );

    when(mockUserRepository.getUserById('test123'))
        .thenAnswer((_) => Future.value(userEntity));

    // Act
    final result = await getUserByIdUseCase.execute('test123');

    // Assert
    expect(result, userEntity);
    verify(mockUserRepository.getUserById('test123'));
    verifyNoMoreInteractions(mockUserRepository);
  });
}