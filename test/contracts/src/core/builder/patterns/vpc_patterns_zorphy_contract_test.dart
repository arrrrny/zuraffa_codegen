// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';

void main() {
  group('RouteSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = RouteSpec.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-1',
        pathParameters: <String, String>{
          'pathParametersKey-alpha-3': 'pathParametersValue-alpha-4',
        },
        queryParameters: <String, String>{
          'queryParametersKey-alpha-4': 'queryParametersValue-alpha-5',
        },
        guards: <String>['guardsItem-alpha-5'],
        guardImports: <String, String>{
          'guardImportsKey-alpha-6': 'guardImportsValue-alpha-7',
        },
        tabs: <RouteSpec>[],
      );
      final clone = RouteSpec.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-1',
        pathParameters: <String, String>{
          'pathParametersKey-alpha-3': 'pathParametersValue-alpha-4',
        },
        queryParameters: <String, String>{
          'queryParametersKey-alpha-4': 'queryParametersValue-alpha-5',
        },
        guards: <String>['guardsItem-alpha-5'],
        guardImports: <String, String>{
          'guardImportsKey-alpha-6': 'guardImportsValue-alpha-7',
        },
        tabs: <RouteSpec>[],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = RouteSpec.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = RouteSpec.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-0',
        pathParameters: <String, String>{
          'pathParametersKey-alpha-1': 'pathParametersValue-alpha-2',
        },
        queryParameters: <String, String>{
          'queryParametersKey-alpha-1': 'queryParametersValue-alpha-2',
        },
        guards: <String>['guardsItem-alpha-1'],
        guardImports: <String, String>{
          'guardImportsKey-alpha-1': 'guardImportsValue-alpha-2',
        },
        tabs: <RouteSpec>[],
      );
      expect(trusted, isA<RouteSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('RouteSpec'));
      expect(rendered, contains('className'));
      expect(rendered, contains('path'));
      expect(rendered, contains('pathParameters'));
      expect(rendered, contains('queryParameters'));
      expect(rendered, contains('guards'));
      expect(rendered, contains('guardImports'));
      expect(rendered, contains('argsSchema'));
      expect(rendered, contains('tabs'));
    });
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
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = RouteSpec.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-1',
        pathParameters: <String, String>{
          'pathParametersKey-alpha-3': 'pathParametersValue-alpha-4',
        },
        queryParameters: <String, String>{
          'queryParametersKey-alpha-4': 'queryParametersValue-alpha-5',
        },
        guards: <String>['guardsItem-alpha-5'],
        guardImports: <String, String>{
          'guardImportsKey-alpha-6': 'guardImportsValue-alpha-7',
        },
        tabs: <RouteSpec>[],
      );
      final updated0 = baseline.copyWith(className: 'className-beta-1');
      expect(updated0.className, equals('className-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(path: 'path-beta-2');
      expect(updated1.path, equals('path-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        pathParameters: <String, String>{
          'pathParametersKey-alpha-3': 'pathParametersValue-beta-5',
        },
      );
      expect(
        updated2.pathParameters,
        equals(<String, String>{
          'pathParametersKey-alpha-3': 'pathParametersValue-beta-5',
        }),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final updated3 = baseline.copyWith(
        queryParameters: <String, String>{
          'queryParametersKey-alpha-4': 'queryParametersValue-beta-6',
        },
      );
      expect(
        updated3.queryParameters,
        equals(<String, String>{
          'queryParametersKey-alpha-4': 'queryParametersValue-beta-6',
        }),
      );
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
      final updated4 = baseline.copyWith(
        guards: <String>['guardsItem-alpha-5', 'guardsItem-beta-6'],
      );
      expect(
        updated4.guards,
        equals(<String>['guardsItem-alpha-5', 'guardsItem-beta-6']),
      );
      expect(updated4, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated4)));
      expect(updated4 != baseline, isTrue);
      expect(baseline != updated4, isTrue);
      expect(updated4.hashCode, isNot(equals(baseline.hashCode)));
      final updated5 = baseline.copyWith(
        guardImports: <String, String>{
          'guardImportsKey-alpha-6': 'guardImportsValue-beta-8',
        },
      );
      expect(
        updated5.guardImports,
        equals(<String, String>{
          'guardImportsKey-alpha-6': 'guardImportsValue-beta-8',
        }),
      );
      expect(updated5, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated5)));
      expect(updated5 != baseline, isTrue);
      expect(baseline != updated5, isTrue);
      expect(updated5.hashCode, isNot(equals(baseline.hashCode)));
      final updated6 = baseline.copyWith(argsSchema: 'argsSchema-beta-7');
      expect(updated6.argsSchema, equals('argsSchema-beta-7'));
      expect(updated6, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated6)));
      expect(updated6 != baseline, isTrue);
      expect(baseline != updated6, isTrue);
      expect(updated6.hashCode, isNot(equals(baseline.hashCode)));
      final cleared6 = updated6.copyWith(argsSchema: null);
      expect(cleared6.argsSchema, isNull);
      expect(cleared6 != updated6, isTrue);
      expect(cleared6, isNot(equals(updated6)));
      final updated7 = baseline.copyWith(tabs: <RouteSpec>[]);
      expect(updated7.tabs, equals(<RouteSpec>[]));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = RouteSpec.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-1',
        pathParameters: <String, String>{
          'pathParametersKey-alpha-3': 'pathParametersValue-alpha-4',
        },
        queryParameters: <String, String>{
          'queryParametersKey-alpha-4': 'queryParametersValue-alpha-5',
        },
        guards: <String>['guardsItem-alpha-5'],
        guardImports: <String, String>{
          'guardImportsKey-alpha-6': 'guardImportsValue-alpha-7',
        },
        tabs: <RouteSpec>[],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['className'] = Object();
      final bad0 = RouteSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<RouteSpec>>());
      expect(
        (bad0 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/className' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['path'] = Object();
      final bad1 = RouteSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<RouteSpec>>());
      expect(
        (bad1 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/path' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['pathParameters'] = Object();
      final bad2 = RouteSpec.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<RouteSpec>>());
      expect(
        (bad2 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/pathParameters' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['queryParameters'] = Object();
      final bad3 = RouteSpec.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<RouteSpec>>());
      expect(
        (bad3 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/queryParameters' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final bad4Wire = Map<String, Object?>.of(validWire);
      bad4Wire['guards'] = Object();
      final bad4 = RouteSpec.fromWire(bad4Wire);
      expect(bad4.isOk, isFalse);
      expect(bad4, isA<BoundaryErr<RouteSpec>>());
      expect(
        (bad4 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/guards' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad4.getOrThrow(), throwsStateError);
      final bad5Wire = Map<String, Object?>.of(validWire);
      bad5Wire['guardImports'] = Object();
      final bad5 = RouteSpec.fromWire(bad5Wire);
      expect(bad5.isOk, isFalse);
      expect(bad5, isA<BoundaryErr<RouteSpec>>());
      expect(
        (bad5 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/guardImports' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad5.getOrThrow(), throwsStateError);
      final bad6Wire = Map<String, Object?>.of(validWire);
      bad6Wire['argsSchema'] = Object();
      final bad6 = RouteSpec.fromWire(bad6Wire);
      expect(bad6.isOk, isFalse);
      expect(bad6, isA<BoundaryErr<RouteSpec>>());
      expect(
        (bad6 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/argsSchema' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad6.getOrThrow(), throwsStateError);
      final omittedNullable_6Wire = Map<String, Object?>.of(validWire);
      omittedNullable_6Wire.remove('argsSchema');
      final omittedNullable_6 = RouteSpec.fromWire(omittedNullable_6Wire);
      expect(omittedNullable_6.isOk, isTrue);
      expect(omittedNullable_6.valueOrNull?.argsSchema, isNull);
      final nullNullable_6Wire = Map<String, Object?>.of(validWire);
      nullNullable_6Wire['argsSchema'] = null;
      final nullNullable_6 = RouteSpec.fromWire(nullNullable_6Wire);
      expect(nullNullable_6.isOk, isTrue);
      expect(nullNullable_6.valueOrNull?.argsSchema, isNull);
      final bad7Wire = Map<String, Object?>.of(validWire);
      bad7Wire['tabs'] = Object();
      final bad7 = RouteSpec.fromWire(bad7Wire);
      expect(bad7.isOk, isFalse);
      expect(bad7, isA<BoundaryErr<RouteSpec>>());
      expect(
        (bad7 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/tabs' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad7.getOrThrow(), throwsStateError);
    });
    test('names the offending entry path inside a map-typed field', () {
      final baseline = RouteSpec.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-1',
        pathParameters: <String, String>{
          'pathParametersKey-alpha-3': 'pathParametersValue-alpha-4',
        },
        queryParameters: <String, String>{
          'queryParametersKey-alpha-4': 'queryParametersValue-alpha-5',
        },
        guards: <String>['guardsItem-alpha-5'],
        guardImports: <String, String>{
          'guardImportsKey-alpha-6': 'guardImportsValue-alpha-7',
        },
        tabs: <RouteSpec>[],
      );
      final validWire = baseline.toWire();
      final badEntry0Wire = Map<String, Object?>.of(validWire);
      badEntry0Wire['pathParameters'] = <String, Object?>{'entry': Object()};
      final badEntry0 = RouteSpec.fromWire(badEntry0Wire);
      expect(badEntry0.isOk, isFalse);
      expect(badEntry0, isA<BoundaryErr<RouteSpec>>());
      expect(
        (badEntry0 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/pathParameters/entry' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => badEntry0.getOrThrow(), throwsStateError);
      final badEntry1Wire = Map<String, Object?>.of(validWire);
      badEntry1Wire['queryParameters'] = <String, Object?>{'entry': Object()};
      final badEntry1 = RouteSpec.fromWire(badEntry1Wire);
      expect(badEntry1.isOk, isFalse);
      expect(badEntry1, isA<BoundaryErr<RouteSpec>>());
      expect(
        (badEntry1 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/queryParameters/entry' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => badEntry1.getOrThrow(), throwsStateError);
      final badEntry2Wire = Map<String, Object?>.of(validWire);
      badEntry2Wire['guardImports'] = <String, Object?>{'entry': Object()};
      final badEntry2 = RouteSpec.fromWire(badEntry2Wire);
      expect(badEntry2.isOk, isFalse);
      expect(badEntry2, isA<BoundaryErr<RouteSpec>>());
      expect(
        (badEntry2 as BoundaryErr<RouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/guardImports/entry' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => badEntry2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(RouteSpecFields.className.name, equals('className'));
      expect(RouteSpecFields.className.jsonKey, equals('className'));
      expect(RouteSpecFields.className.pointer, equals('/className'));
      expect(RouteSpecFields.path.name, equals('path'));
      expect(RouteSpecFields.path.jsonKey, equals('path'));
      expect(RouteSpecFields.path.pointer, equals('/path'));
      expect(RouteSpecFields.pathParameters.name, equals('pathParameters'));
      expect(RouteSpecFields.pathParameters.jsonKey, equals('pathParameters'));
      expect(RouteSpecFields.pathParameters.pointer, equals('/pathParameters'));
      expect(RouteSpecFields.queryParameters.name, equals('queryParameters'));
      expect(
        RouteSpecFields.queryParameters.jsonKey,
        equals('queryParameters'),
      );
      expect(
        RouteSpecFields.queryParameters.pointer,
        equals('/queryParameters'),
      );
      expect(RouteSpecFields.guards.name, equals('guards'));
      expect(RouteSpecFields.guards.jsonKey, equals('guards'));
      expect(RouteSpecFields.guards.pointer, equals('/guards'));
      expect(RouteSpecFields.guardImports.name, equals('guardImports'));
      expect(RouteSpecFields.guardImports.jsonKey, equals('guardImports'));
      expect(RouteSpecFields.guardImports.pointer, equals('/guardImports'));
      expect(RouteSpecFields.argsSchema.name, equals('argsSchema'));
      expect(RouteSpecFields.argsSchema.jsonKey, equals('argsSchema'));
      expect(RouteSpecFields.argsSchema.pointer, equals('/argsSchema'));
      expect(RouteSpecFields.tabs.name, equals('tabs'));
      expect(RouteSpecFields.tabs.jsonKey, equals('tabs'));
      expect(RouteSpecFields.tabs.pointer, equals('/tabs'));
      expect(RouteSpecFields.all.length, 8);
      expect(RouteSpecFields.all.first.name, equals('className'));
      expect(
        RouteSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{
          'className',
          'path',
          'pathParameters',
          'queryParameters',
          'guards',
          'guardImports',
          'argsSchema',
          'tabs',
        }),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = RouteSpecMockData.single(seed: 3);
      expect(seededOnce, equals(RouteSpecMockData.single(seed: 3)));
      final seededList = RouteSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(RouteSpecMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(RouteSpecMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(RouteSpecMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(RouteSpecMockData.single(seed: 3)),
      );
      expect(
        RouteSpecMockData.single(seed: 3),
        isNot(equals(RouteSpecMockData.single(seed: 9))),
      );
    });
  });
  group('RouterSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = RouterSpec.fromTrusted(
        functionName: 'functionName-alpha-0',
        routes: <RouteSpec>[
          RouteSpec.fromTrusted(
            className: 'className-alpha-3',
            path: 'path-alpha-4',
            pathParameters: <String, String>{
              'pathParametersKey-alpha-6': 'pathParametersValue-alpha-7',
            },
            queryParameters: <String, String>{
              'queryParametersKey-alpha-7': 'queryParametersValue-alpha-8',
            },
            guards: <String>['guardsItem-alpha-8'],
            guardImports: <String, String>{
              'guardImportsKey-alpha-9': 'guardImportsValue-alpha-10',
            },
            tabs: <RouteSpec>[],
          ),
        ],
        notFoundRoute: 'notFoundRoute-alpha-2',
      );
      final clone = RouterSpec.fromTrusted(
        functionName: 'functionName-alpha-0',
        routes: <RouteSpec>[
          RouteSpec.fromTrusted(
            className: 'className-alpha-3',
            path: 'path-alpha-4',
            pathParameters: <String, String>{
              'pathParametersKey-alpha-6': 'pathParametersValue-alpha-7',
            },
            queryParameters: <String, String>{
              'queryParametersKey-alpha-7': 'queryParametersValue-alpha-8',
            },
            guards: <String>['guardsItem-alpha-8'],
            guardImports: <String, String>{
              'guardImportsKey-alpha-9': 'guardImportsValue-alpha-10',
            },
            tabs: <RouteSpec>[],
          ),
        ],
        notFoundRoute: 'notFoundRoute-alpha-2',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = RouterSpec.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = RouterSpec.fromTrusted(
        functionName: 'functionName-alpha-0',
        routes: <RouteSpec>[
          RouteSpec.fromTrusted(
            className: 'className-alpha-2',
            path: 'path-alpha-3',
            pathParameters: <String, String>{
              'pathParametersKey-alpha-5': 'pathParametersValue-alpha-6',
            },
            queryParameters: <String, String>{
              'queryParametersKey-alpha-6': 'queryParametersValue-alpha-7',
            },
            guards: <String>['guardsItem-alpha-7'],
            guardImports: <String, String>{
              'guardImportsKey-alpha-8': 'guardImportsValue-alpha-9',
            },
            tabs: <RouteSpec>[],
          ),
        ],
        notFoundRoute: 'notFoundRoute-alpha-0',
      );
      expect(trusted, isA<RouterSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('RouterSpec'));
      expect(rendered, contains('functionName'));
      expect(rendered, contains('routes'));
      expect(rendered, contains('notFoundRoute'));
    });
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
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = RouterSpec.fromTrusted(
        functionName: 'functionName-alpha-0',
        routes: <RouteSpec>[
          RouteSpec.fromTrusted(
            className: 'className-alpha-3',
            path: 'path-alpha-4',
            pathParameters: <String, String>{
              'pathParametersKey-alpha-6': 'pathParametersValue-alpha-7',
            },
            queryParameters: <String, String>{
              'queryParametersKey-alpha-7': 'queryParametersValue-alpha-8',
            },
            guards: <String>['guardsItem-alpha-8'],
            guardImports: <String, String>{
              'guardImportsKey-alpha-9': 'guardImportsValue-alpha-10',
            },
            tabs: <RouteSpec>[],
          ),
        ],
        notFoundRoute: 'notFoundRoute-alpha-2',
      );
      final updated0 = baseline.copyWith(functionName: 'functionName-beta-1');
      expect(updated0.functionName, equals('functionName-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(
        routes: <RouteSpec>[
          RouteSpec.fromTrusted(
            className: 'className-alpha-3',
            path: 'path-alpha-4',
            pathParameters: <String, String>{
              'pathParametersKey-alpha-6': 'pathParametersValue-alpha-7',
            },
            queryParameters: <String, String>{
              'queryParametersKey-alpha-7': 'queryParametersValue-alpha-8',
            },
            guards: <String>['guardsItem-alpha-8'],
            guardImports: <String, String>{
              'guardImportsKey-alpha-9': 'guardImportsValue-alpha-10',
            },
            tabs: <RouteSpec>[],
          ),
          RouteSpec.fromTrusted(
            className: 'className-beta-6',
            path: 'path-beta-7',
            pathParameters: <String, String>{
              'pathParametersKey-alpha-8': 'pathParametersValue-beta-10',
            },
            queryParameters: <String, String>{
              'queryParametersKey-alpha-9': 'queryParametersValue-beta-11',
            },
            guards: <String>['guardsItem-alpha-10', 'guardsItem-beta-11'],
            guardImports: <String, String>{
              'guardImportsKey-alpha-11': 'guardImportsValue-beta-13',
            },
            tabs: <RouteSpec>[],
          ),
        ],
      );
      expect(
        updated1.routes,
        equals(<RouteSpec>[
          RouteSpec.fromTrusted(
            className: 'className-alpha-3',
            path: 'path-alpha-4',
            pathParameters: <String, String>{
              'pathParametersKey-alpha-6': 'pathParametersValue-alpha-7',
            },
            queryParameters: <String, String>{
              'queryParametersKey-alpha-7': 'queryParametersValue-alpha-8',
            },
            guards: <String>['guardsItem-alpha-8'],
            guardImports: <String, String>{
              'guardImportsKey-alpha-9': 'guardImportsValue-alpha-10',
            },
            tabs: <RouteSpec>[],
          ),
          RouteSpec.fromTrusted(
            className: 'className-beta-6',
            path: 'path-beta-7',
            pathParameters: <String, String>{
              'pathParametersKey-alpha-8': 'pathParametersValue-beta-10',
            },
            queryParameters: <String, String>{
              'queryParametersKey-alpha-9': 'queryParametersValue-beta-11',
            },
            guards: <String>['guardsItem-alpha-10', 'guardsItem-beta-11'],
            guardImports: <String, String>{
              'guardImportsKey-alpha-11': 'guardImportsValue-beta-13',
            },
            tabs: <RouteSpec>[],
          ),
        ]),
      );
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(notFoundRoute: 'notFoundRoute-beta-3');
      expect(updated2.notFoundRoute, equals('notFoundRoute-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = RouterSpec.fromTrusted(
        functionName: 'functionName-alpha-0',
        routes: <RouteSpec>[
          RouteSpec.fromTrusted(
            className: 'className-alpha-3',
            path: 'path-alpha-4',
            pathParameters: <String, String>{
              'pathParametersKey-alpha-6': 'pathParametersValue-alpha-7',
            },
            queryParameters: <String, String>{
              'queryParametersKey-alpha-7': 'queryParametersValue-alpha-8',
            },
            guards: <String>['guardsItem-alpha-8'],
            guardImports: <String, String>{
              'guardImportsKey-alpha-9': 'guardImportsValue-alpha-10',
            },
            tabs: <RouteSpec>[],
          ),
        ],
        notFoundRoute: 'notFoundRoute-alpha-2',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['functionName'] = Object();
      final bad0 = RouterSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<RouterSpec>>());
      expect(
        (bad0 as BoundaryErr<RouterSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/functionName' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['routes'] = Object();
      final bad1 = RouterSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<RouterSpec>>());
      expect(
        (bad1 as BoundaryErr<RouterSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/routes' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['notFoundRoute'] = Object();
      final bad2 = RouterSpec.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<RouterSpec>>());
      expect(
        (bad2 as BoundaryErr<RouterSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/notFoundRoute' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(RouterSpecFields.functionName.name, equals('functionName'));
      expect(RouterSpecFields.functionName.jsonKey, equals('functionName'));
      expect(RouterSpecFields.functionName.pointer, equals('/functionName'));
      expect(RouterSpecFields.routes.name, equals('routes'));
      expect(RouterSpecFields.routes.jsonKey, equals('routes'));
      expect(RouterSpecFields.routes.pointer, equals('/routes'));
      expect(RouterSpecFields.notFoundRoute.name, equals('notFoundRoute'));
      expect(RouterSpecFields.notFoundRoute.jsonKey, equals('notFoundRoute'));
      expect(RouterSpecFields.notFoundRoute.pointer, equals('/notFoundRoute'));
      expect(RouterSpecFields.all.length, 3);
      expect(RouterSpecFields.all.first.name, equals('functionName'));
      expect(
        RouterSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{'functionName', 'routes', 'notFoundRoute'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = RouterSpecMockData.single(seed: 3);
      expect(seededOnce, equals(RouterSpecMockData.single(seed: 3)));
      final seededList = RouterSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(RouterSpecMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(RouterSpecMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(RouterSpecMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(RouterSpecMockData.single(seed: 3)),
      );
      expect(
        RouterSpecMockData.single(seed: 3),
        isNot(equals(RouterSpecMockData.single(seed: 9))),
      );
    });
  });
}
