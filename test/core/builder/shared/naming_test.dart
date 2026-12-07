import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/naming.dart';

void main() {
  group('snakeCase', () {
    test('lowercases a single word', () {
      expect(snakeCase('User'), 'user');
    });

    test('splits PascalCase into snake_case', () {
      expect(snakeCase('UserRepository'), 'user_repository');
      expect(snakeCase('RemoteUserDataSource'), 'remote_user_data_source');
      expect(snakeCase('User'), 'user');
    });

    test('keeps an acronym run together before a new word', () {
      expect(snakeCase('InMemoryUserDataSource'), 'in_memory_user_data_source');
      expect(
        snakeCase('PlayIntegritySecurityProvider'),
        'play_integrity_security_provider',
      );
    });

    test('lowercases an already-snake stem unchanged', () {
      expect(snakeCase('user'), 'user');
      expect(
        snakeCase('av_foundation_camera_provider'),
        'av_foundation_camera_provider',
      );
    });

    test('is deterministic — same input, same stem', () {
      const input = 'AvFoundationCameraProvider';
      expect(snakeCase(input), snakeCase(input));
      expect(snakeCase(input), 'av_foundation_camera_provider');
    });
  });

  group('useCaseClassName', () {
    test('appends exactly one UseCase suffix', () {
      expect(useCaseClassName('UpdateProduct'), 'UpdateProductUseCase');
    });

    test('does not double an already-suffixed name', () {
      // zuraffa_codegen#171: `make usecase:UpdateProductUseCase` used to emit
      // `class UpdateProductUseCaseUseCase`, which compiles but names the class
      // after its own suffix.
      expect(useCaseClassName('UpdateProductUseCase'), 'UpdateProductUseCase');
      expect(
        useCaseClassName('UpdateProductUseCase'),
        isNot(endsWith('UseCaseUseCase')),
      );
    });

    test('is idempotent', () {
      final once = useCaseClassName('UpdateProduct');
      expect(useCaseClassName(once), once);
    });

    test(
      'keeps a bare UseCase rather than emitting nothing before the suffix',
      () {
        expect(useCaseClassName('UseCase'), 'UseCase');
      },
    );
  });

  group('useCaseTaskName', () {
    test('strips the one UseCase suffix', () {
      expect(useCaseTaskName('UpdateProductUseCase'), 'UpdateProduct');
    });

    test('leaves a bare task name alone', () {
      expect(useCaseTaskName('UpdateProduct'), 'UpdateProduct');
    });

    test(
      'keeps a name that is only the suffix — a task name is never empty',
      () {
        expect(useCaseTaskName('UseCase'), 'UseCase');
      },
    );

    test('resolves the same task name for both spellings', () {
      expect(
        useCaseTaskName('UpdateProductUseCase'),
        useCaseTaskName('UpdateProduct'),
      );
    });
  });
}
