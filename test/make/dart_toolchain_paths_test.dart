import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/dart_toolchain_paths.dart';

/// Toolchain discovery without a consumer package: an injected environment
/// pins every branch, and one real SDK proves the recognizer.
void main() {
  group('DartToolchainPaths', () {
    test('an explicit SDK path wins and is normalized', () {
      final paths = DartToolchainPaths(environment: const {});
      final sdk = p.join(Directory.systemTemp.path, 'sdk', '..', 'sdk');

      expect(paths.resolveSdkPath(sdk), p.normalize(p.absolute(sdk)));
    });

    test('pubCacheRoot honours PUB_CACHE before the home default', () {
      expect(
        DartToolchainPaths(environment: {'PUB_CACHE': '/opt/pub'}).pubCacheRoot,
        p.normalize(p.absolute('/opt/pub')),
      );
      expect(
        DartToolchainPaths(environment: {'HOME': '/home/someone'}).pubCacheRoot,
        p.normalize(p.join('/home/someone', '.pub-cache')),
      );
      expect(DartToolchainPaths(environment: const {}).pubCacheRoot, isNull);
    });

    test('flutterRoot reads FLUTTER_ROOT and falls back to the SDK layout', () {
      final configured = DartToolchainPaths(
        environment: const {'FLUTTER_ROOT': '/opt/flutter'},
      );
      expect(configured.flutterRoot(null), p.normalize('/opt/flutter'));

      final checkout = Directory.systemTemp.createTempSync('zfa_flutter_');
      addTearDown(() => checkout.deleteSync(recursive: true));
      Directory(p.join(checkout.path, 'packages', 'flutter'))
          .createSync(recursive: true);
      File(p.join(checkout.path, 'packages', 'flutter', 'pubspec.yaml'))
          .writeAsStringSync('name: flutter\n');
      final fakeSdk = p.join(checkout.path, 'bin', 'cache', 'dart-sdk');

      expect(
        DartToolchainPaths(environment: const {}).flutterRoot(fakeSdk),
        p.normalize(checkout.path),
      );
      expect(
        DartToolchainPaths(environment: const {}).flutterRoot(null),
        isNull,
      );
    });

    test('isDartSdk recognises a real SDK and rejects a plain directory', () {
      final sdk = DartToolchainPaths(environment: const {})
          .resolveSdkPath(null);
      expect(sdk, isNotNull, reason: 'the test run itself has a Dart SDK');
      expect(DartToolchainPaths.isDartSdk(sdk!), isTrue);

      final plain = Directory.systemTemp.createTempSync('zfa_not_sdk_');
      addTearDown(() => plain.deleteSync(recursive: true));
      expect(DartToolchainPaths.isDartSdk(plain.path), isFalse);
    });

    test('resolvedIfExists resolves a real path and refuses a missing one', () {
      final temp = Directory.systemTemp.createTempSync('zfa_resolved_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final file = File(p.join(temp.path, 'file.txt'))..writeAsStringSync('x');

      expect(DartToolchainPaths.resolvedIfExists(file.path), isNotNull);
      expect(
        DartToolchainPaths.resolvedIfExists(p.join(temp.path, 'missing')),
        isNull,
      );
    });
  });
}
