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
}
