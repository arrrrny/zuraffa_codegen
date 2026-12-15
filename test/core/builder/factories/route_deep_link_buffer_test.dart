import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/route_deep_link_buffer.dart';

void main() {
  group('routeDeepLinkBufferClass', () {
    final source = DartEmitter(useNullSafetySyntax: true)
        .visitClass(routeDeepLinkBufferClass())
        .toString();

    test('is the final buffer class with a required home path', () {
      expect(source, contains('final class ZfaDeepLinkBuffer'));
      expect(source, contains('required this.homePath'));
      expect(source, contains('final String homePath;'));
    });

    test('keeps pending locations in a mutable FIFO', () {
      expect(source, contains('final List<String> _pending = <String>[];'));
      expect(source, contains('List<String> get pending'));
      expect(source, contains('List<String>.unmodifiable(_pending)'));
      expect(source, contains('bool get hasPending'));
      expect(source, contains('_pending.isNotEmpty'));
    });

    test('parks every non-home location and replays FIFO', () {
      expect(source, contains('String park(String location)'));
      expect(source, contains('location != homePath'));
      expect(source, contains('_pending.add(location);'));
      expect(source, contains('String? take()'));
      expect(source, contains('_pending.removeAt(0)'));
    });
  });
}
