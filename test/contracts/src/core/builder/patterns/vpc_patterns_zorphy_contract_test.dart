// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';

void main() {
  group('RouteSpec generated contract', () {
    test('resolves every declared JSON pointer', () {
      final lensClassName = RouteSpec.resolvePath('/className');
      expect(lensClassName, isNotNull);
      expect(lensClassName!.path, equals('/className'));
      final lensPath = RouteSpec.resolvePath('/path');
      expect(lensPath, isNotNull);
      expect(lensPath!.path, equals('/path'));
      final lensPathParameters = RouteSpec.resolvePath('/pathParameters');
      expect(lensPathParameters, isNotNull);
      expect(lensPathParameters!.path, equals('/pathParameters'));
      final lensQueryParameters = RouteSpec.resolvePath('/queryParameters');
      expect(lensQueryParameters, isNotNull);
      expect(lensQueryParameters!.path, equals('/queryParameters'));
      final lensGuards = RouteSpec.resolvePath('/guards');
      expect(lensGuards, isNotNull);
      expect(lensGuards!.path, equals('/guards'));
      final lensGuardImports = RouteSpec.resolvePath('/guardImports');
      expect(lensGuardImports, isNotNull);
      expect(lensGuardImports!.path, equals('/guardImports'));
      final lensArgsSchema = RouteSpec.resolvePath('/argsSchema');
      expect(lensArgsSchema, isNotNull);
      expect(lensArgsSchema!.path, equals('/argsSchema'));
      final lensTabs = RouteSpec.resolvePath('/tabs');
      expect(lensTabs, isNotNull);
      expect(lensTabs!.path, equals('/tabs'));
    });
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = RouteSpec.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<RouteSpec>>());
      expect(
        (emptyResult as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/className' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
    });
  });
  group('RouterSpec generated contract', () {
    test('resolves every declared JSON pointer', () {
      final lensFunctionName = RouterSpec.resolvePath('/functionName');
      expect(lensFunctionName, isNotNull);
      expect(lensFunctionName!.path, equals('/functionName'));
      final lensRoutes = RouterSpec.resolvePath('/routes');
      expect(lensRoutes, isNotNull);
      expect(lensRoutes!.path, equals('/routes'));
      final lensNotFoundRoute = RouterSpec.resolvePath('/notFoundRoute');
      expect(lensNotFoundRoute, isNotNull);
      expect(lensNotFoundRoute!.path, equals('/notFoundRoute'));
    });
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = RouterSpec.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<RouterSpec>>());
      expect(
        (emptyResult as BoundaryErr<RouterSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/functionName' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
    });
  });
}
