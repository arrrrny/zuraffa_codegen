import 'package:test/test.dart';
import 'package:vm_service/vm_service.dart' as vm;
import 'package:zuraffa_codegen/src/mcp/vm_service_xray_connection.dart';

void main() {
  group('xrayWebSocketUri (#63)', () {
    test('turns the printed http VM service URI into a WebSocket URI', () {
      expect(
        xrayWebSocketUri(Uri.parse('http://127.0.0.1:8181/abc=/')).toString(),
        'ws://127.0.0.1:8181/abc=/ws',
      );
    });

    test('adds the ws path when the printed URI has none', () {
      expect(
        xrayWebSocketUri(Uri.parse('http://127.0.0.1:8181')).toString(),
        'ws://127.0.0.1:8181/ws',
      );
    });

    test('upgrades https to wss', () {
      expect(
        xrayWebSocketUri(Uri.parse('https://host/token=/')).toString(),
        'wss://host/token=/ws',
      );
    });

    test('passes an already-WebSocket URI through untouched', () {
      const uri = 'ws://127.0.0.1:8181/abc=/ws';
      expect(xrayWebSocketUri(Uri.parse(uri)).toString(), uri);
    });

    test('appends /ws to a path ending in ws but not the /ws segment', () {
      expect(
        xrayWebSocketUri(Uri.parse('http://host/abcws')).toString(),
        'ws://host/abcws/ws',
      );
    });

    test('rejects an unsupported scheme instead of guessing one', () {
      expect(
        () => xrayWebSocketUri(Uri.parse('unix:/tmp/vm.sock')),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('unsupported VM service URI scheme'),
          ),
        ),
      );
    });
  });

  group('xrayLibraryCandidates (#63)', () {
    test('maps library refs to bridge candidates, skipping id-less refs', () {
      final candidates = xrayLibraryCandidates([
        vm.LibraryRef(
          id: 'libs/1',
          uri: 'package:app/src/zfa_xray.dart',
          name: 'zfa_xray',
        ),
        vm.LibraryRef(id: null, uri: 'package:app/main.dart'),
        null,
      ]);

      expect(candidates, hasLength(1));
      expect(candidates.single.id, 'libs/1');
      expect(candidates.single.uri, 'package:app/src/zfa_xray.dart');
    });
  });

  group('xrayStringOf (#63)', () {
    test('reads the String an evaluate response carries', () {
      final response = vm.InstanceRef(
        kind: vm.InstanceKind.kString,
        id: 'objects/1',
        valueAsString: '{"records":[]}',
      );

      expect(xrayStringOf(response), '{"records":[]}');
    });

    test('an ErrorRef answer is not a String and says why', () {
      final response = vm.ErrorRef(
        kind: 'UnhandledException',
        id: 'objects/2',
        message: 'zfaXrayQueryStoreJson is not defined',
      );

      expect(xrayStringOf(response), isNull);
      expect(xrayEvaluateFailure(response), contains('not defined'));
    });

    test('a non-string instance is not a String answer', () {
      final response = vm.InstanceRef(
        kind: vm.InstanceKind.kNull,
        id: 'objects/3',
        valueAsString: 'null',
      );

      expect(xrayStringOf(response), isNull);
      expect(xrayEvaluateFailure(response), contains('Null'));
    });
  });

  group('xrayDartUriFromArgs (#63)', () {
    test('reads the --vm-service flag in both spellings', () {
      expect(
        xrayDartUriFromArgs(['--vm-service', 'http://127.0.0.1:8181/abc=/']),
        'http://127.0.0.1:8181/abc=/',
      );
      expect(
        xrayDartUriFromArgs(['--vm-service=http://127.0.0.1:8181/abc=/']),
        'http://127.0.0.1:8181/abc=/',
      );
    });

    test('falls back to VM_SERVICE_URL when the flag is absent', () {
      expect(
        xrayDartUriFromArgs(
          const [],
          env: const {'VM_SERVICE_URL': 'http://127.0.0.1:9000/t=/ '},
        ),
        'http://127.0.0.1:9000/t=/',
      );
    });

    test('reports no URI when neither the flag nor the env carries one', () {
      expect(xrayDartUriFromArgs(const ['--other']), isNull);
    });

    test('a flag wins over the environment', () {
      expect(
        xrayDartUriFromArgs(
          ['--vm-service', 'http://flag/'],
          env: const {'VM_SERVICE_URL': 'http://env/'},
        ),
        'http://flag/',
      );
    });
  });
}
