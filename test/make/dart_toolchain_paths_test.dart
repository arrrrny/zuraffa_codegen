import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/dart_toolchain_paths.dart';

/// Toolchain discovery without a consumer package: an injected environment
/// pins every branch, and one real SDK proves the recognizer.

/// The wrapper file name a Flutter checkout exposes on `PATH`: `dart` off
/// Windows, `dart.bat` on it (the plan's Windows case).
String flutterWrapperName() => Platform.isWindows ? 'dart.bat' : 'dart';

/// A fake Flutter checkout: `<root>/bin/<wrapper>` is a shell wrapper, not an
/// SDK root, and the SDK it launches sits at `<root>/bin/cache/dart-sdk`.
Directory fakeFlutterWithBundledSdk() {
  final flutter = Directory.systemTemp.createTempSync('zfa_flutter_wrapper_');
  Directory(p.join(flutter.path, 'bin')).createSync(recursive: true);
  File(p.join(flutter.path, 'bin', flutterWrapperName()))
      .writeAsStringSync('#!/bin/sh\nexec true\n');
  Directory(p.join(flutter.path, 'bin', 'cache', 'dart-sdk', 'lib'))
      .createSync(recursive: true);
  File(
    p.join(flutter.path, 'bin', 'cache', 'dart-sdk', 'lib', 'libraries.json'),
  ).writeAsStringSync('{}\n');
  // the AOT-style running executable: present, but not named `dart`
  File(p.join(flutter.path, 'bin', 'zfa')).writeAsStringSync('aot\n');
  return flutter;
}

/// A plain Dart SDK root: `bin/dart[.exe]` plus the `lib/libraries.json`
/// marker `isDartSdk` recognises.
Directory fakeDartSdk() {
  final sdk = Directory.systemTemp.createTempSync('zfa_sdk_');
  final executable = Platform.isWindows ? 'dart.exe' : 'dart';
  Directory(p.join(sdk.path, 'bin')).createSync(recursive: true);
  File(p.join(sdk.path, 'bin', executable))
      .writeAsStringSync('#!/bin/sh\nexec true\n');
  Directory(p.join(sdk.path, 'lib')).createSync(recursive: true);
  File(p.join(sdk.path, 'lib', 'libraries.json')).writeAsStringSync('{}\n');
  return sdk;
}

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

  group('Flutter-bundled SDK behind a PATH wrapper', () {
    test(
      'a wrapper on PATH resolves the bundled SDK with FLUTTER_ROOT unset',
      () {
        final flutter = fakeFlutterWithBundledSdk();
        addTearDown(() => flutter.deleteSync(recursive: true));

        final paths = DartToolchainPaths(
          // the AOT `zfa` shape: a running executable that is not named `dart`,
          // so the resolvedExecutable branch cannot answer
          executable: p.join(flutter.path, 'bin', 'zfa'),
          environment: {
            'PATH': p.join(flutter.path, 'bin'),
          }, // FLUTTER_ROOT unset
        );

        expect(
          paths.resolveSdkPath(null),
          File(p.join(flutter.path, 'bin', 'cache', 'dart-sdk'))
              .resolveSymbolicLinksSync(),
        );
      },
    );

    test('a wrapper on PATH resolves the bundled SDK even when FLUTTER_ROOT '
        'points elsewhere', () {
      final flutter = fakeFlutterWithBundledSdk();
      addTearDown(() => flutter.deleteSync(recursive: true));
      final other = Directory.systemTemp.createTempSync('zfa_other_flutter_');
      addTearDown(() => other.deleteSync(recursive: true));

      final paths = DartToolchainPaths(
        executable: p.join(flutter.path, 'bin', 'zfa'),
        environment: {
          'PATH': p.join(flutter.path, 'bin'),
          'FLUTTER_ROOT': other.path,
        },
      );

      expect(
        paths.resolveSdkPath(null),
        File(p.join(flutter.path, 'bin', 'cache', 'dart-sdk'))
            .resolveSymbolicLinksSync(),
      );
    });

    test('a real Dart SDK on PATH still resolves to the SDK root', () {
      final sdk = fakeDartSdk();
      addTearDown(() => sdk.deleteSync(recursive: true));

      final paths = DartToolchainPaths(
        executable: p.join(sdk.path, 'bin', 'zfa'), // not named `dart`
        environment: {'PATH': p.join(sdk.path, 'bin')},
      );

      expect(
        paths.resolveSdkPath(null),
        Directory(sdk.path).resolveSymbolicLinksSync(),
      );
    });

    test('a wrapper without a bundled SDK does not resolve', () {
      final wrapper = Directory.systemTemp.createTempSync('zfa_wrapper_');
      addTearDown(() => wrapper.deleteSync(recursive: true));
      Directory(p.join(wrapper.path, 'bin')).createSync(recursive: true);
      File(p.join(wrapper.path, 'bin', flutterWrapperName()))
          .writeAsStringSync('#!/bin/sh\nexec true\n');
      File(p.join(wrapper.path, 'bin', 'zfa')).writeAsStringSync('aot\n');

      final paths = DartToolchainPaths(
        executable: p.join(wrapper.path, 'bin', 'zfa'),
        environment: {'PATH': p.join(wrapper.path, 'bin')},
      );

      expect(paths.resolveSdkPath(null), isNull);
    });
  });
}
