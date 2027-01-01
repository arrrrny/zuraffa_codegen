import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/runtime_factory.dart';

/// The provider-emitter half of the runtime axis (issue #789).
///
/// The part is not importable on its own, so its contract is asserted through
/// the library it belongs to: [RuntimeFactory] must emit the market context,
/// app version gate, flight recorder and compute pool providers this part
/// declares.
void main() {
  group('runtime provider emitters', () {
    const coreVersion = '8.0.0-dev.44';

    Map<String, String> emitted() => {
      for (final op in const RuntimeFactory().emit(coreVersion: coreVersion))
        op.path: op.content!,
    };

    test('the market provider owns one signal and one fan-out', () {
      final source = emitted()[RuntimeFactory.marketContextPath]!;
      expect(source, contains('class ZfaMarketContextProvider'));
      expect(source, contains('ZfaSignal<ZfaMarketContext> _market'));
      expect(source, contains('void update(ZfaMarketContext next)'));
      expect(source, contains('featureFlags?.market = next;'));
      expect(source, contains('versionGate?.market = next;'));
      expect(source, contains('flightRecorder?.recordMarketContext(next);'));
    });

    test('the version gate backs the service with a source and a cache', () {
      final source = emitted()[RuntimeFactory.appVersionGatePath]!;
      expect(source, contains('class AppVersionGateProvider'));
      expect(source, contains('implements AppVersionPolicySource'));
      expect(source, contains('ZfaAppVersionPolicy'));
      expect(source, contains('return fetchPolicy();'));
    });

    test('the flight recorder archives JSONL on disk', () {
      final source = emitted()[RuntimeFactory.flightRecorderPath]!;
      expect(source, contains('class FileFlightRecorderArchive'));
      expect(source, contains('implements ZfaFlightRecorderArchive'));
      expect(source, contains('class ZfaFlightRecorderProvider'));
      expect(source, contains('exportBundle'));
    });

    test('two flight-recorder exports never overwrite each other', () {
      final source = emitted()[RuntimeFactory.flightRecorderPath]!;
      expect(
        source,
        contains('file.createSync(exclusive: true);'),
        reason: 'the bundle name must be claimed exclusively, not probed',
      );
      expect(
        source,
        isNot(contains('while (file.existsSync())')),
        reason:
            'the check-then-write probe is the TOCTOU window; the claim '
            'must close it so concurrent exports cannot pick one path',
      );
      expect(source, contains('zfa-\$stamp-\$suffix.zfa.trace.json'));
    });

    test('the compute pool bounds concurrency and observes cancellation', () {
      final source = emitted()[RuntimeFactory.computePoolPath]!;
      expect(source, contains('class IsolateComputePool'));
      expect(source, contains('implements ZfaComputePool'));
      expect(source, contains('Isolate.run'));
      expect(source, contains('abortFailure'));
      expect(source, contains('final aborted = context?.abortFailure;'));
    });

    test('every emitted part of the axis parses', () {
      for (final entry in emitted().entries) {
        final result = parseString(
          content: entry.value,
          throwIfDiagnostics: false,
        );
        expect(result.errors, isEmpty, reason: entry.key);
      }
    });

    test('an initializing formal never carries a type annotation', () {
      final annotated = RegExp(
        r'^\s*(?!required )(?!covariant )\w+ this\.',
        multiLine: true,
      );
      for (final entry in emitted().entries) {
        expect(
          annotated.hasMatch(entry.value),
          isFalse,
          reason: '${entry.key} annotates an initializing formal',
        );
      }
      expect(
        emitted()[RuntimeFactory.flightRecorderPath],
        contains('this.maxBytes = 4 * 1024 * 1024,'),
      );
    });

    /// Every survivor the secondary mutation sweep filed for this part
    /// (`mutation-scope-di-bootstrap.xml`) is pinned here by its exact
    /// emitted fragment: an emitter change that drops or rewrites one of
    /// these lines is a contract change, not a refactor.
    test('the flight recorder archive pins its bounded JSONL write', () {
      final source = emitted()[RuntimeFactory.flightRecorderPath]!;
      expect(source, contains('final bytes = utf8.encode(line).length + 1;'));
      expect(
        source,
        contains('if (kept.isNotEmpty && total + bytes > maxBytes) break;'),
      );
      expect(source, contains('kept.add(line);'));
      expect(source, contains('total += bytes;'));
      expect(source, contains('file.parent.createSync(recursive: true);'));
    });

    test(
      'the flight recorder archive writes its JSONL atomically via temp+rename',
      () {
        final source = emitted()[RuntimeFactory.flightRecorderPath]!;
        expect(
          source,
          contains(
            r"temp.writeAsStringSync(content.isEmpty ? '' : '$content\n');",
          ),
          reason:
              'the archive must stage its JSONL through the temp writer, '
              'writing a trailing newline for non-empty content',
        );
        expect(
          source,
          contains('temp.renameSync(file.path);'),
          reason:
              'the archive write must rename the temp into place; dropping the '
              'rename leaves the destination unwritten (the temp is deleted in '
              'finally), so the archive silently stops recording',
        );
        expect(source, contains('} finally {'));
        expect(source, contains('temp.deleteSync();'));
        expect(
          source,
          isNot(contains('file.writeAsStringSync(content')),
          reason:
              'the archive must never write the JSONL directly to the '
              'destination outside the temp+rename path',
        );
      },
    );

    test('the flight recorder provider pins its constructor defaults', () {
      final source = emitted()[RuntimeFactory.flightRecorderPath]!;
      expect(
        source,
        contains(r"file: File('${directory.path}/zfa_flight_records.jsonl'),"),
      );
      expect(source, contains('int maxBytes = 1024 * 1024,'));
      expect(source, contains('int archiveMaxBytes = 4 * 1024 * 1024,'));
    });

    test('the flight recorder provider pins its bundle export', () {
      final source = emitted()[RuntimeFactory.flightRecorderPath]!;
      expect(source, contains('directory.createSync(recursive: true);'));
      expect(
        source,
        contains(
          r"var file = File('${directory.path}/zfa-$stamp.zfa.trace.json');",
        ),
      );
      expect(
        source,
        contains(
          r"file = File('${directory.path}/zfa-$stamp-$suffix.zfa.trace.json');",
        ),
      );
      expect(source, contains('file.writeAsStringSync(bundle.toTraceJson());'));
      expect(
        source,
        contains('file.createSync(exclusive: true);'),
        reason: 'the bundle name must be claimed exclusively, not probed',
      );
      expect(
        source,
        contains('on PathExistsException'),
        reason: 'a claimed path gains the numeric suffix on collision',
      );
      expect(
        source,
        contains('/// Freezes the ring into a bundle and writes it beside the'),
      );
    });

    test('the version gate writes its policy through a temp file', () {
      final source = emitted()[RuntimeFactory.appVersionGatePath]!;
      expect(
        source,
        contains('temp.writeAsStringSync(jsonEncode(policy.toWire()));'),
      );
      expect(source, contains('temp.renameSync(file.path);'));
      expect(source, contains('} finally {'));
      expect(source, contains('temp.deleteSync();'));
      expect(
        source,
        contains('on FileSystemException {'),
        reason: 'a cleanup failure must never mask the write/rename error',
      );
    });

    /// Issue #1159: two writes must never target one shared temp path, or the
    /// loser of the race renames the winner's half-written bytes. Finding 7:
    /// the staging name is a short basename in the destination directory, so a
    /// destination near the 255-byte component limit stays writable.
    test('a write never shares its temporary path with a concurrent write', () {
      for (final path in const [
        RuntimeFactory.appVersionGatePath,
        RuntimeFactory.flightRecorderPath,
      ]) {
        final source = emitted()[path]!;
        expect(
          source,
          isNot(contains(r"File('${file.path}.$pid-${_tempSeq++}.tmp')")),
          reason: '$path still hangs the temp name off the destination',
        );
        expect(
          source,
          contains(r'.zfa-$pid-$_isolateTag-${_tempSeq++}.tmp'),
          reason: '$path must make every temp name short and isolate-unique',
        );
        expect(
          source,
          contains(
            'static final int _isolateTag = identityHashCode(Object());',
          ),
          reason: '$path must declare the per-isolate tag',
        );
        expect(
          source,
          contains('static int _tempSeq = 0;'),
          reason: '$path must keep the per-write counter',
        );
      }
    });

    test('the flight recorder archive read guards a FileSystemException', () {
      final source = emitted()[RuntimeFactory.flightRecorderPath]!;
      expect(
        source,
        contains(
          RegExp(
            r'try\s*\{\s*final records = <ZfaFlightRecord>\[\];\s*'
            r'for \(final line in file\.readAsLinesSync\(\)\)[\s\S]*?'
            r'\}\s*on FileSystemException\s*\{\s*'
            r'return const <ZfaFlightRecord>\[\];\s*\}',
          ),
        ),
        reason:
            'read must wrap the JSONL read in a FileSystemException guard '
            'that answers an empty list, like AppVersionGateProvider.read',
      );
    });

    test('the market provider applies every update to its dependents', () {
      final source = emitted()[RuntimeFactory.marketContextPath]!;
      expect(source, contains('_apply(next);'));
    });
  });
}
