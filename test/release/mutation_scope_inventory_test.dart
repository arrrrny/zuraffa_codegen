/// The mutation-scope inventory gate (AGENTS.md rules 11 and 13).
///
/// `zuraffa_core` and `zorphy` each carry one manifest; this repo partitions the
/// same rule across four (`mutation-scope.xml`, `-catalog`, `-di-bootstrap`
/// and the GraphQL config) because the CI sweep shades those trees
/// separately. Four manifests are still one scope, so the invariant is the
/// same: **every hand-written
/// `lib/**/*.dart` file is either swept or recorded as deliberately unswept,
/// and no generated output is ever either.**
///
/// The recorded-unswept half lives in `mutation-scope-exempt.txt`, one
/// `<path><TAB><reason>` per line, sorted. `zorphy` exempts its proof layer the
/// same way — by declaration, reported, never hidden — and the reason is what
/// makes that different from a file nobody remembered to list.
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_mutation_gate/zuraffa_mutation_gate.dart';

const String _scopeManifests = 'mutation-scope.xml';
const String _catalogManifest = 'mutation-scope-catalog.xml';
const String _diBootstrapManifest = 'mutation-scope-di-bootstrap.xml';
const String _graphqlManifest = 'mutation-graphql.config.xml';
const String _exemptRegistry = 'mutation-scope-exempt.txt';

/// Every `mutation-*.xml` manifest committed at the repository root.
///
/// Discovered, never listed: a new manifest is a new scope declaration, and a
/// hardcoded list would let it land unswept by simply not being on the list.
List<String> committedManifests() =>
    Directory('.')
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .where((name) => RegExp(r'^mutation-.*\.xml$').hasMatch(name))
        .toList()
      ..sort();

/// Directories whose files count as automation: a workflow or a script.
const List<String> automationRoots = <String>['.github/workflows', 'scripts'];

/// What a file must contain to count as SWEEPING a manifest it names.
///
/// A manifest named in a comment or a diff predicate is not a sweep: the
/// catalog and di-bootstrap manifests were already named by
/// `scripts/mutation_scope_delta.sh` while no job ever swept them (#399). Only
/// a name that sits beside the sweep itself counts, and only the sweep counts:
/// grading a report (`mutation_gate.sh --scope`) is not running the mutants, so
/// it cannot make a manifest swept on its own.
const List<String> sweepMarkers = <String>[
  'dart run zuraffa_mutation_test',
  'dart run mutation_test',
];

/// The text of every automation file under [automationRoots], by path.
Map<String, String> automationSources() {
  final sources = <String, String>{};
  for (final root in automationRoots) {
    final directory = Directory(root);
    if (!directory.existsSync()) continue;
    for (final entity in directory.listSync()) {
      if (entity is! File) continue;
      sources[entity.path.replaceAll(r'\', '/')] = entity.readAsStringSync();
    }
  }
  return sources;
}

/// The manifests a sweeping automation file names.
///
/// Judge code, not prose: a marker named in a comment is not a sweep, so the
/// source is stripped of shell/YAML `#` comment lines and XML `<!-- -->`
/// comments before it is matched.
Set<String> sweptManifests(
  Map<String, String> sources,
  Iterable<String> manifests,
) {
  final swept = <String>{};
  for (final source in sources.values) {
    final code = source
        .replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '')
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('#'))
        .join('\n');
    if (!sweepMarkers.any(code.contains)) continue;
    for (final manifest in manifests) {
      if (code.contains(manifest)) swept.add(manifest);
    }
  }
  return swept;
}

/// The files a manifest entry declares: a literal path, or a `*` glob.
Set<String> resolveManifestEntry(String entry, Iterable<String> candidates) {
  final normalized = MutationScope.normalizePath(entry);
  if (!normalized.contains('*')) return {normalized};
  final pattern = MutationScope.globToRegExp(normalized);
  return candidates.where(pattern.hasMatch).toSet();
}

/// The most registry entries this repo may declare (AGENTS.md rule 13).
///
/// A ceiling, not a target: promoting a file into a manifest lowers the real
/// count and this constant must be lowered in the same PR. Raising it is a
/// reviewed decision — `zmutation_gate ratchet` only ever lowers it.
///
/// Raised 45 -> 46 for `lib/src/app/xray_seam_factory.dart` (zuraffa_codegen#757),
/// then to 51 by the X-Ray split plus `zfa audit` (zuraffa_codegen#868): the
/// seam factory is now eight X-Ray emitter entries, each a pure `code_builder`
/// emitter pinned by its own `test/app/xray_*_test.dart` plus the app
/// compiles-clean gate that runs the emitted tree under
/// `dart analyze --fatal-infos` and executes the emitted E2E suite, and
/// `lib/src/commands/audit_command.dart` is pinned by
/// `test/commands/audit_command_test.dart` and delegates to the doctor checks.
/// Sweeping these mutants would re-run those gates per mutant, so they stay
/// unswept until a cheaper grading command exists.
///
/// Then to 77 by the monolith decomposition (zuraffa_codegen#749): a monolith
/// already declared unswept became several unswept parts, so the ENTRY count
/// grows (43 -> 77 across both changes) while the unswept LINE count does not
/// (19,969 -> 20,092, the delta being part-directive and import boilerplate).
/// No new unswept logic was added; sweeping the parts is the same survivor
/// backlog the parents carried, so it stays a ratchet job.
///
/// Then to 75 by the module-size decomposition (zuraffa_codegen#1160):
/// `lib/tdd_verify_branch.dart` crossed the 500-line ceiling, so its
/// non-mirror test resolver moved into `lib/tdd_verify_test_graph.dart` as a
/// part of the same library. That part is 201 lines of newly written
/// resolver, not a decomposition of existing code, so this is a new unswept
/// file: the entry is bookkeeping because the whole `lib/tdd_verify.dart`
/// library is already exempt under #184 and the sweep grades none of it.
/// Entry count 74 -> 75 (the 77 above was lowered to 74 by ratchet
/// promotions since), the same survivor backlog.
///
/// Then back to 72 by the mutation ratchet (`mutation-ratchet/auto`): three
/// files were promoted from `mutation-scope-exempt.txt` into
/// `mutation-scope.xml`, so entry count 75 -> 72.
///
/// Then to 74 by the module-size decomposition of the X-Ray seam (split by
/// #868): `xray_probe_emitter.dart` and `xray_test_client_emitter.dart` each
/// crossed the 500-line ceiling, so the UI probes moved into
/// `xray_ui_probe_emitter.dart` and the client transports into
/// `xray_test_client_transport_emitter.dart`. Both are parts of the same
/// library, already exempt as a whole under #757, so the entries are
/// bookkeeping just like the #1160 pair above: entry count 72 -> 74, the same
/// survivor backlog. Each split file carries its paired test.
///
/// Both lines together: 74 raised, then 3 promoted by the ratchet, so entry
/// count 74 -> 71 and the constant follows to 71. The ratchet keeps lowering
/// it on every batch: it is a ceiling, never a target.
///
/// Then to 72 by the test-after waiver reader (zuraffa_codegen#1440):
/// `lib/tdd_verify_waiver.dart` is a new part of the already-exempt
/// `lib/tdd_verify.dart` library, so the entry is bookkeeping exactly like the
/// #1160 pair above and the sweep grades none of it. Entry count 71 -> 72, the
/// same survivor backlog. #1453 then promoted the xray seam batch
/// (xray_seam_factory, xray_test_client_transport_emitter,
/// durable_storage_factory) once their mutants were killed, so entry count
/// 72 -> 69 and the constant follows to 69.
///
/// Then to 70 by the #2010 module-size decomposition of
/// `durable_storage_engine_emitters.dart`: the apply emitters moved into a new
/// part, `durable_storage_engine_apply_emitters.dart`, which is exempt exactly
/// like its six sibling emitter parts (parts of the swept
/// `durable_storage_factory` parent, unswept until killed, #184). Sweeping the
/// new part alone would double-count the swept parent and break parity with
/// its six exempt siblings, so it joins the exempt list; the parent sweep
/// covers the library, so the new part adds no unswept mutants — only the
/// exempt entry count, 69 -> 70, the same #1160 pattern (a new part from a
/// module-size decomposition, with the constant following). Reviewed per
/// AGENTS.md rule 13.
///
/// Then to 71 by the public GraphQL barrel (issue #2116):
/// `lib/graphql.dart` is a pure re-export barrel — five `export` directives
/// and no logic, so no suite can grade a mutant of it (the same weight-0
/// precedent as `lib/src/cli/zfa_cli.dart`). It must be recorded exempt or the
/// inventory gate flags it undecided; entry count 70 -> 71, the same kind of
/// bookkeeping entry as #1160/#1440, reviewed per AGENTS.md rule 13.
///
/// Then to 69 by the #2305 promotion of two standalone low-weight files —
/// `lib/src/core/builder/shared/spec_library.dart` (5 mutants) and
/// `lib/src/core/builder/shared/naming.dart` (7) — swept with zero surviving
/// mutants under a command that runs their paired suites. Both are standalone
/// (not parts of a scoped parent), so nothing double-counts.
/// `check_sandbox.dart` (2/10 survivors) and `ast_helper.dart` (4/13) were
/// evaluated in the same sweep and stay exempt: promoting them needs assertion
/// work beyond this promotion. Entry count 71 -> 69 and the constant follows
/// to 69. Reviewed per AGENTS.md rule 13.
///
/// Then to 71 by the #2504 decomposition of
/// `lib/src/dda/plugins/durable/durable_type_syntax.dart` into two parts of
/// the same library — `durable_type_import_resolver.dart` and
/// `durable_type_syntax_core.dart` — both exempt exactly like their swept
/// parent (#184), so entry count 69 -> 71, the same survivor backlog. Reviewed
/// per AGENTS.md rule 13.
///
/// Then to 94 by the #2118 GraphQL config work (`zfa graphql generate
/// --config`): `lib/src/cli/graphql_command.dart` and
/// `lib/src/graphql/config/graphql_generate_config.dart` are new hand-written
/// libraries with their paired suites, unswept pending mutant measurement, so
/// they join the same survivor backlog as every other new file. Entry count
/// 92 -> 94, the same backlog. Reviewed per AGENTS.md rule 13.
// #2612: +4 entries for the new part files (emission_helpers_core/_sync_pull/
// _sync_push and durable_storage_task_emitters_idem), each a part of an exempt
// parent, unswept until their mutants are measured and killed. The count follows
// (it is a ceiling, not an exact count); reviewed per AGENTS.md rule 13.
// #2664: +1 entry for durable_storage_outbox_emitters.dart, the outbox/cursor
// split part of the exempt durable_storage_factory.dart library, unswept until
// its mutants are measured and killed; reviewed per AGENTS.md rule 13.
// #2709: +1 exempt entry for the new check_sandbox_workspace.dart part (a
// module-size decomposition of the exempt lib/src/make/check_sandbox.dart,
// itself 20 measured mutants under #184); the count follows (it is a ceiling,
// not an exact count); reviewed per AGENTS.md rule 13.
const int mutationBacklogBudget = 105;

/// Scoped `lib/src/cli/**` files that carry no mutable body: export barrels.
///
/// `zfa_cli.dart` is a handful of `export` directives (`weight 0` in
/// `mutation-weights.txt`), so no suite can grade it — the gate that pairs a
/// cli promotion with its suite must not demand one for it.
const Set<String> zeroMutantCliBarrels = <String>{'lib/src/cli/zfa_cli.dart'};

/// The three suffixes the builders write in place (`build_to: source`).
final RegExp generatedPart = RegExp(r'\.(g|zfa|zorphy)\.dart$');

/// The `<file>` entries a `mutation_test` manifest declares.
Set<String> scopedTargets(String manifestXml) =>
    RegExp('<file>([^<]+)</file>')
        .allMatches(manifestXml)
        .map((m) => m.group(1)!.trim())
        .toSet();

/// The `<command group="test">` bodies a manifest declares.
///
/// Tolerant of the other attributes a `<command>` carries — `expected-return`,
/// `working-directory`, `timeout`. The previous pattern matched the literal
/// `<command group="test">`, which held only because every manifest in this repo
/// happened to declare group alone; the moment one carried a per-mutant
/// `timeout` the helper reported no commands at all and every manifest looked
/// like it declared none.
List<String> manifestCommands(String manifestXml) =>
    RegExp(r'<command\b[^>]*\bgroup="test"[^>]*>([^<]+)</command>')
        .allMatches(manifestXml)
        .map((m) => m.group(1)!.trim())
        .toList();

/// `lib/src/<path>.dart`'s paired suite, per the 1:1 pairing rule
/// (AGENTS.md rule 11): `lib/src/a/b.dart` -> `test/a/b_test.dart`.
String pairedTestPath(String path) {
  final relative = path.startsWith('lib/src/')
      ? path.substring('lib/src/'.length)
      : path.substring('lib/'.length);
  return 'test/${relative.replaceAll('.dart', '')}_test.dart';
}

/// The whitespace-separated path tokens of a shell command, trailing slashes
/// stripped so `test/self_host/` and `test/self_host` match alike.
Set<String> commandTokens(String command) => command
    .split(RegExp(r'\s+'))
    .map(
      (token) =>
          token.endsWith('/') ? token.substring(0, token.length - 1) : token,
    )
    .toSet();

/// Does [tokens] name [paired] itself, or a directory above it under `test/`?
///
/// A directory token reaches every test beneath it — `test/core` grades
/// `test/core/builder/factories/x_test.dart` without listing it. A file token
/// that merely shares a prefix (`test/self_host_lockstep_test.dart`) is not a
/// directory and must not stand in for `test/self_host`, so the ancestor walk
/// matches whole path components, not string prefixes.
bool commandCovers(Set<String> tokens, String paired) {
  if (tokens.contains(paired)) return true;
  var directory = paired.substring(0, paired.lastIndexOf('/'));
  while (directory.startsWith('test/')) {
    if (tokens.contains(directory)) return true;
    if (directory == 'test') break;
    directory = directory.substring(0, directory.lastIndexOf('/'));
  }
  return false;
}

/// Scoped `lib/src/**` files with measured mutants whose paired suite the
/// declaring manifest's `<command>` never runs.
///
/// A mutant is judged by the suites its `<command>` names, so promoting a file
/// without widening the command leaves every one of its mutants alive — and
/// the sweep report then reads exactly like a file with no assertions, which
/// is the loop #194 closed by hand. `zmutation_gate ratchet` copies the
/// command block verbatim into a batch manifest and edits only `<files>`, so
/// it cannot satisfy rule 13 on its own: this set is what makes the duty a gate
/// instead of prose.
///
/// Generalized from the cli-only check (#2201): every scoped `lib/src/**` file
/// with a non-zero measured mass is judged by the manifest that declares it,
/// not just the cli ones. Zero-mass rows (export barrels like
/// `lib/src/cli/zfa_cli.dart`) carry no mutant and are skipped: nothing to
/// grade, no suite to demand.
Set<String> ungradedFiles({
  required Map<String, Set<String>> scopedByManifest,
  required Map<String, List<String>> commandsByManifest,
  required Map<String, int> weights,
}) {
  final ungraded = <String>{};
  for (final entry in scopedByManifest.entries) {
    final tokens = commandTokens(
      (commandsByManifest[entry.key] ?? const <String>[]).join(' '),
    );
    for (final path in entry.value) {
      if (!path.startsWith('lib/src/')) continue;
      if (generatedPart.hasMatch(path)) continue;
      final weight = weights[path];
      if (weight == null || weight == 0) continue;
      if (commandCovers(tokens, pairedTestPath(path))) continue;
      ungraded.add(path);
    }
  }
  return ungraded;
}

/// The version this repo pins in every manifest header.
String? manifestVersion(String manifestXml) =>
    RegExp('<mutations version="([^"]+)">').firstMatch(manifestXml)?.group(1);

/// `path<TAB>reason` declarations from the exemption registry.
Map<String, String> exemptDeclarations(String registrySource) {
  final declared = <String, String>{};
  for (final raw in registrySource.split('\n')) {
    final line = raw.trimRight();
    if (line.isEmpty || line.trimLeft().startsWith('#')) continue;
    final tab = line.indexOf('\t');
    if (tab < 0) {
      declared[line.trim()] = '';
      continue;
    }
    declared[line.substring(0, tab).trim()] = line.substring(tab + 1).trim();
  }
  return declared;
}

/// Every normalized `.dart` path under [rootDir].
List<String> dartFilesUnder(String rootDir) {
  final directory = Directory(rootDir);
  if (!directory.existsSync()) return const <String>[];
  return directory
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.path.replaceAll(r'\', '/'))
      .where((path) => path.endsWith('.dart'))
      .toList(growable: false)
    ..sort();
}

/// Hand-written sources that are in neither a manifest nor the registry: a file
/// that entered `lib/` and was never decided on.
Set<String> undecidedSources({
  required Iterable<String> libFiles,
  required Set<String> scoped,
  required Map<String, String> exempt,
}) => libFiles
    .where((path) => !generatedPart.hasMatch(path))
    .where((path) => !scoped.contains(path) && !exempt.containsKey(path))
    .toSet();

/// Generated output that leaked into a manifest or the registry.
///
/// A generated part in scope is worse than a missing hand-written file: its
/// mutant set is emitted boilerplate, so the gate would report survivors no
/// hand-written test can kill.
Set<String> generatedInScope({
  required Set<String> scoped,
  required Map<String, String> exempt,
}) => {
  ...scoped.where(generatedPart.hasMatch),
  ...exempt.keys.where(generatedPart.hasMatch),
};

/// Declared paths that name nothing on disk.
Set<String> ghostDeclarations({
  required Set<String> scoped,
  required Map<String, String> exempt,
  required bool Function(String path) exists,
}) => {
  ...scoped.where((path) => !exists(path)),
  ...exempt.keys.where((path) => !exists(path)),
};

/// Registry entries without a reason: an exemption nobody can review.
Set<String> unreasonedExemptions(Map<String, String> exempt) =>
    exempt.entries.where((e) => e.value.isEmpty).map((e) => e.key).toSet();

/// The files a manifest set declares, with every entry resolved against the
/// real file list.
///
/// A `*` glob names the files it matches, never its own text: comparing raw
/// entry text against the exemption registry lets a glob overlap an exempt
/// file silently, which is the state #737 promoted the eight GraphQL files out
/// of. Literal entries resolve to themselves, so this is unchanged for them.
Set<String> resolvedTargets(
  Map<String, Set<String>> byManifest,
  Iterable<String> candidates,
) => {
  for (final entries in byManifest.values)
    for (final entry in entries) ...resolveManifestEntry(entry, candidates),
};

/// Files declared by more than one manifest, which the sweep would mutate twice.
Map<String, List<String>> multiplyDeclared(
  Map<String, Set<String>> byManifest,
) {
  final owners = <String, List<String>>{};
  for (final entry in byManifest.entries) {
    for (final path in entry.value) {
      (owners[path] ??= <String>[]).add(entry.key);
    }
  }
  owners.removeWhere((_, manifests) => manifests.length < 2);
  return owners;
}

/// The manifest set this repo commits, in the order the CI shards run them.
const List<String> manifests = <String>[
  _scopeManifests,
  _catalogManifest,
  _diBootstrapManifest,
  _graphqlManifest,
];

void main() {
  final libFiles = dartFilesUnder('lib');
  final byManifest = <String, Set<String>>{
    for (final manifest in manifests)
      manifest: File(manifest).existsSync()
          ? scopedTargets(File(manifest).readAsStringSync())
          : const <String>{},
  };
  final scoped = byManifest.values.expand((paths) => paths).toSet();
  final exempt = File(_exemptRegistry).existsSync()
      ? exemptDeclarations(File(_exemptRegistry).readAsStringSync())
      : const <String, String>{};

  group('mutation scope inventory (AGENTS.md rule 11)', () {
    test('every hand-written lib/**/*.dart source is swept or exempt-by-declaration', () {
      expect(libFiles, isNotEmpty);

      expect(
        undecidedSources(libFiles: libFiles, scoped: scoped, exempt: exempt),
        isEmpty,
        reason:
            'AGENTS.md: a hand-written lib/**/*.dart source is either added to '
            'a mutation-scope manifest or declared in $_exemptRegistry with a '
            'reason, in the PR that adds it. Anything else is never swept, so '
            'its mutants are neither killed nor reported.',
      );
    });

    test('no generated output is a scope member or an exemption', () {
      expect(
        generatedInScope(scoped: scoped, exempt: exempt),
        isEmpty,
        reason:
            'Generated `*.zorphy.dart` / `*.g.dart` / `*.zfa.dart` output is '
            'emitted boilerplate: mutating it grades the generator, and an '
            'equivalent mutant in it would cost a hand-written exclusion proof. '
            'Cover each library with the emitted '
            'test/contracts/<library>_zorphy_contract_test.dart suite; opt into '
            'an audit sweep with `--include-generated` instead of listing it.',
      );
    });

    test('no file is declared by two manifests', () {
      final doubled = multiplyDeclared(byManifest);
      expect(
        doubled,
        isEmpty,
        reason:
            'Shards would mutate these files twice and count their mutants '
            'twice in the aggregate: $doubled',
      );
    });

    test('no file is both swept and exempt', () {
      final resolved = resolvedTargets(byManifest, libFiles);
      final overlap = resolved.intersection(exempt.keys.toSet()).toList()
        ..sort();
      expect(
        overlap,
        isEmpty,
        reason:
            'A path in a manifest AND in $_exemptRegistry is two contradicting '
            'declarations: the sweep grades it while the registry says nobody '
            'grades it. The overlap used to be silent because a `*` glob '
            'resolved onto exempt files without naming them (#737). Give each '
            'file exactly one owner: promote it (and delete the exemption) or '
            'narrow the manifest entry.',
      );
    });

    test('a glob manifest entry resolves to the files it matches', () {
      expect(
        resolvedTargets(
          <String, Set<String>>{
            'mutation-x.xml': <String>{'lib/src/emitters/*.dart'},
          },
          <String>[
            'lib/src/emitters/a.dart',
            'lib/src/emitters/nested/b.dart',
            'lib/src/other.dart',
          ],
        ),
        <String>{'lib/src/emitters/a.dart'},
        reason:
            'A `*` stays inside one path segment, so the resolved set is what '
            'the sweep would actually mutate.',
      );
    });

    test('no manifest entry or exemption is a ghost', () {
      expect(
        ghostDeclarations(
          scoped: scoped,
          exempt: exempt,
          exists: (path) => File(path).existsSync(),
        ),
        isEmpty,
        reason:
            'A declaration that names nothing makes the gate pass over nothing. '
            'Delete the entry; a renamed file needs its new path, not a stale '
            'one left to rot.',
      );
    });

    test('the backlog only shrinks', () {
      expect(
        exempt.length,
        lessThanOrEqualTo(mutationBacklogBudget),
        reason:
            'AGENTS.md rule 13: $_exemptRegistry is a to-do list, so an entry '
            'that was not there before means a file got further from coverage. '
            'Promote it into a manifest instead, or lower the budget here and '
            'say why in the PR. ${exempt.length} declared, budget '
            '$mutationBacklogBudget.',
      );
    });

    test('the scope floor (issue #2316): mutation-scope.xml declares at least 320 files', () {
      // The ratchet: the up-front scope never shrinks below the committed floor.
      // It sat at 223 when the floor was raised; the #2316 promotion carried it
      // to 329 (77.4% of the 425 hand-written lib sources, >= the 75% target).
      final scope = File(_scopeManifests).readAsStringSync();
      final declared = RegExp(r'<file>([^<]+)</file>').allMatches(scope).length;
      expect(
        declared,
        greaterThanOrEqualTo(320),
        reason:
            'issue #2316: the up-front mutation scope must stay at or above 320 '
            'guarded files (75% of the hand-written lib sources). Found $declared.',
      );
    });

    test('every exemption carries a reason', () {
      expect(
        unreasonedExemptions(exempt),
        isEmpty,
        reason:
            'An exemption without a reason is indistinguishable from a file '
            'nobody remembered to list. State why the file is out of the sweep.',
      );
    });

    test('every manifest pins the mutation_test schema version and a test command', () {
      for (final manifest in manifests) {
        final xml = File(manifest).readAsStringSync();
        expect(
          manifestVersion(xml),
          '1.2',
          reason:
              '$manifest must pin `<mutations version="1.2">`: it is the schema '
              'mutation_test reads, and an unpinned manifest silently follows '
              'whatever the resolved tool declares.',
        );
        expect(
          manifestCommands(xml),
          isNotEmpty,
          reason:
              '$manifest declares no `<command group="test">` to sweep with.',
        );
      }
    });

    test('every committed scope manifest is inventoried', () {
      final declaring = committedManifests()
          .where(
            (manifest) =>
                scopedTargets(File(manifest).readAsStringSync()).isNotEmpty,
          )
          .toList();
      expect(
        manifests,
        containsAll(declaring),
        reason:
            'A root `mutation-*.xml` that declares files but is missing from '
            '`manifests` is invisible to the overlap invariant and to '
            'multiplyDeclared: add it to the list, so its declarations are '
            'judged like every other manifest\'s.',
      );
    });

    test('every non-zero-weight scoped lib/src file is graded by its paired suite', () {
      final weights = MutationWeights.parse(
        File('mutation-weights.txt').readAsStringSync(),
      ).byPath;
      final scopedByManifest = <String, Set<String>>{
        for (final manifest in manifests)
          manifest: File(manifest).existsSync()
              ? scopedTargets(File(manifest).readAsStringSync())
              : const <String>{},
      };
      final commandsByManifest = <String, List<String>>{
        for (final manifest in manifests)
          manifest: manifestCommands(File(manifest).readAsStringSync()),
      };
      final checked = <String>{
        for (final entries in scopedByManifest.values)
          for (final path in entries)
            if (path.startsWith('lib/src/') &&
                !generatedPart.hasMatch(path) &&
                (weights[path] ?? 0) != 0)
              path,
      };
      expect(
        checked,
        isNotEmpty,
        reason:
            'No non-zero-weight scoped `lib/src/**` file is graded, so this '
            'gate grades nothing: a promotion that names its paired suite must '
            'keep at least one such file.',
      );
      expect(
        checked.where((path) => path.startsWith('lib/src/cli/')),
        isNotEmpty,
        reason:
            'No mutable `lib/src/cli/**` file is in the checked set, so a '
            'promotion that names its paired suite could hide behind an empty '
            'cli gate.',
      );

      final ungraded = ungradedFiles(
        scopedByManifest: scopedByManifest,
        commandsByManifest: commandsByManifest,
        weights: weights,
      );
      expect(
        ungraded,
        isEmpty,
        reason:
            'AGENTS.md rule 13: a scoped `lib/src/**` file with measured '
            'mutants whose paired suite its declaring manifest\'s `<command>` '
            'never runs has every mutant survive, and the sweep report cannot '
            'be told apart from a file with no assertions (#194). Widen the '
            'command in the PR that moves or promotes the file. Ungraded:\n'
            '${ungraded.join('\n')}',
      );
    });

    test('the persistence CRUD emitters file is graded by its paired test', () {
      // Issue #2201: this file sat in mutation-scope.xml, whose command never
      // ran its paired suite, so its mutants survived with a green sweep. The
      // fix moves it to the manifest whose command does; the regression pins
      // the move AND the coverage, whichever manifest ends up hosting it.
      const target = 'lib/src/self_host/persistence_adapter_crud_emitters.dart';
      final owners = <String>[
        for (final manifest in manifests)
          if (scopedTargets(File(manifest).readAsStringSync()).contains(target))
            manifest,
      ];
      expect(
        owners,
        isNotEmpty,
        reason:
            '$target is in no manifest — a scoped file must be graded '
            'somewhere',
      );
      expect(
        owners,
        isNot(contains(_scopeManifests)),
        reason:
            '$target must leave mutation-scope.xml, whose command never '
            'ran its paired suite (issue #2201); it is graded by the manifest '
            'that does',
      );
      expect(
        owners,
        hasLength(1),
        reason:
            '$target must be declared by exactly one manifest, found in: '
            '${owners.join(', ')}',
      );
      final command = manifestCommands(File(owners.single).readAsStringSync())
          .join(' ');
      expect(
        commandCovers(commandTokens(command), pairedTestPath(target)),
        isTrue,
        reason:
            '$owners.single must run ${pairedTestPath(target)} or a '
            'directory above it; a manifest that does not run the paired '
            'suite grades no mutant of this file (issue #2201)',
      );
    });

    test('every generated part is paired with a non-empty contract suite', () {
      final parts = libFiles.where(generatedPart.hasMatch).toList()..sort();
      expect(
        parts,
        isNotEmpty,
        reason:
            'No generated part found: either the build_runner output moved or '
            'the zorphy:zorphy_contract_test builder stopped running.',
      );

      final unpaired = <String>[];
      for (final part in parts) {
        // Non-`zorphy` output has no emitted suite; `*.g.dart` / `*.zfa.dart`
        // are pinned by the generator's own golden gates instead.
        if (!part.endsWith('.zorphy.dart')) continue;
        // `lib/src/a/b.zorphy.dart` -> `test/contracts/src/a/b_zorphy_contract_test.dart`
        final relative = part.substring(
          'lib/'.length,
          part.length - '.zorphy.dart'.length,
        );
        final suite = 'test/contracts/${relative}_zorphy_contract_test.dart';
        if (!File(suite).existsSync() ||
            !File(suite).readAsStringSync().contains('void main(')) {
          unpaired.add('$part -> $suite');
        }
      }

      expect(
        unpaired,
        isEmpty,
        reason:
            'A part outside mutation scope is covered only by its emitted '
            'contract suite. Re-run `dart run build_runner build '
            '--delete-conflicting-outputs`.',
      );
    });
  });

  // Issue #2201: the generalized coverage rule, pinned on synthetic inputs so
  // a data change cannot mask a logic regression — and so the cli-only scope
  // is shown to have widened to every non-zero-weight scoped lib/src file.
  group('the generalized coverage rule (issue #2201)', () {
    test('a paired test named in the command is graded', () {
      expect(
        ungradedFiles(
          scopedByManifest: {
            'mutation-scope.xml': {'lib/src/cli/app_command.dart'},
          },
          commandsByManifest: {
            'mutation-scope.xml': const [
              'dart test test/cli/app_command_test.dart',
            ],
          },
          weights: const {'lib/src/cli/app_command.dart': 55},
        ),
        isEmpty,
      );
    });

    test('a directory token grades the paired test beneath it', () {
      // `test/core` is not the paired test; it is the directory above it.
      expect(
        ungradedFiles(
          scopedByManifest: {
            'mutation-scope.xml': {
              'lib/src/core/builder/factories/durable_phase_call.dart',
            },
          },
          commandsByManifest: {
            'mutation-scope.xml': const ['dart test test/core'],
          },
          weights: const {
            'lib/src/core/builder/factories/durable_phase_call.dart': 1,
          },
        ),
        isEmpty,
      );
    });

    test('an uncovered non-zero-weight file is ungraded, and a same-prefix FILE token is not a directory', () {
      // Mirrors the #2201 defect exactly: the manifest runs a sibling file
      // under test/self_host but neither the paired test nor the test/self_host
      // directory, so the mutants survive with a green sweep.
      expect(
        ungradedFiles(
          scopedByManifest: {
            'mutation-scope.xml': {
              'lib/src/self_host/persistence_adapter_crud_emitters.dart',
            },
          },
          commandsByManifest: {
            'mutation-scope.xml': const [
              'dart test test/self_host/self_host_lockstep_test.dart',
            ],
          },
          weights: const {
            'lib/src/self_host/persistence_adapter_crud_emitters.dart': 15,
          },
        ),
        {'lib/src/self_host/persistence_adapter_crud_emitters.dart'},
      );
    });

    test('a directory token for the same parent does grade it', () {
      expect(
        ungradedFiles(
          scopedByManifest: {
            'mutation-scope.xml': {
              'lib/src/self_host/persistence_adapter_crud_emitters.dart',
            },
          },
          commandsByManifest: {
            'mutation-scope.xml': const ['dart test test/self_host'],
          },
          weights: const {
            'lib/src/self_host/persistence_adapter_crud_emitters.dart': 15,
          },
        ),
        isEmpty,
      );
    });

    test('a zero-mass row (export barrel) is not ungraded', () {
      expect(
        ungradedFiles(
          scopedByManifest: {
            'mutation-scope.xml': {'lib/src/cli/zfa_cli.dart'},
          },
          commandsByManifest: {
            'mutation-scope.xml': const [
              'dart test test/cli/app_command_test.dart',
            ],
          },
          weights: const {'lib/src/cli/zfa_cli.dart': 0},
        ),
        isEmpty,
      );
    });

    test('a weightless manifest is outside the non-zero-weight scope', () {
      // The issue scopes the generalization to non-zero-weight files; the
      // moved file's own coverage is pinned by 'the persistence CRUD emitters
      // file is graded by its paired test' instead.
      expect(
        ungradedFiles(
          scopedByManifest: {
            'mutation-scope-di-bootstrap.xml': {
              'lib/src/self_host/persistence_adapter_crud_emitters.dart',
            },
          },
          commandsByManifest: {
            'mutation-scope-di-bootstrap.xml': const [
              'dart test -j 2 test/self_host',
            ],
          },
          weights: const {}, // no mass row: not a graded mutant set here
        ),
        isEmpty,
      );
    });
  });

  // Issue #399: a manifest nothing sweeps is a scope declaration that buys no
  // coverage. The catalog, di-bootstrap and graphql manifests sat in exactly
  // that state while 36 hand-written sources were "covered" on paper.
  group('mutation scope automation (issue #399)', () {
    test('every manifest that declares a hand-written source is swept by automation', () {
      final manifests = committedManifests();
      expect(
        manifests,
        containsAll(<String>[
          _scopeManifests,
          _catalogManifest,
          _diBootstrapManifest,
          'mutation-graphql.config.xml',
        ]),
        reason:
            'the manifest set this test judges changed; if a manifest was '
            'renamed, rename it here too, never drop it silently',
      );

      final swept = sweptManifests(automationSources(), manifests);

      // A source can be declared by more than one manifest; it is covered when
      // ANY manifest that declares it is swept.
      final owners = <String, Set<String>>{};
      for (final manifest in manifests) {
        final xml = File(manifest).readAsStringSync();
        for (final entry in scopedTargets(xml)) {
          for (final path in resolveManifestEntry(entry, libFiles)) {
            (owners[path] ??= <String>{}).add(manifest);
          }
        }
      }

      final orphaned =
          owners.entries
              .where((entry) => entry.value.intersection(swept).isEmpty)
              .map((entry) => '${entry.key} (${entry.value.join(', ')})')
              .toList()
            ..sort();

      expect(
        orphaned,
        isEmpty,
        reason:
            'These hand-written sources are declared in a manifest that no '
            'workflow or script ever sweeps, so their mutants are neither '
            'killed nor reported. Add the manifest to a sweeping automation '
            'file (the nightly lane is .github/workflows/mutation-secondary.yaml '
            'through scripts/mutation_secondary.sh), or promote the file into '
            'a manifest that is already swept: $orphaned',
      );
    });

    test('a comment or a grading call is not a sweep', () {
      final sources = <String, String>{
        'scripts/fake.sh':
            '''
# dart run zuraffa_mutation_test $_catalogManifest
scripts/mutation_gate.sh --scope $_catalogManifest
''',
      };
      expect(sweptManifests(sources, <String>[_catalogManifest]), isEmpty);
    });

    test('a real sweep invocation is a sweep', () {
      final sources = <String, String>{
        'scripts/fake.sh':
            'dart run zuraffa_mutation_test -f all $_catalogManifest\n',
      };
      expect(sweptManifests(sources, <String>[_catalogManifest]), <String>{
        _catalogManifest,
      });
    });

    test('the nightly lane rotates over every unswept manifest', () {
      final script = File('scripts/mutation_secondary.sh');
      expect(
        script.existsSync(),
        isTrue,
        reason: 'the nightly sweep script is missing',
      );
      final source = script.readAsStringSync();
      for (final manifest in <String>[
        _catalogManifest,
        _diBootstrapManifest,
        'mutation-graphql.config.xml',
      ]) {
        expect(
          source,
          contains(manifest),
          reason:
              '$manifest is not in the nightly rotation, so it would never be '
              'swept even though the lane exists',
        );
      }
    });
  });
}
