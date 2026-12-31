import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/emission_helpers.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';

/// The exact current `compareAndSet` bodies (the byte-identity target),
/// copied from the emitters on master.

  const String _currentInMemoryCasBody =
      'final T? current;\n'
      'final String keyDigest;\n'
      'try {\n'
      '  keyDigest = zfaPrincipalKeyDigest(_descriptor, key);\n'
      '  current = zfaUntracked(() => _store.read<T>(_descriptor, key));\n'
      '} on Object catch (error, stackTrace) {\n'
      '  return Result<T?, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "      code: 'store.cas.unsupported',\n"
      '    ),\n'
      '  );\n'
      '}\n'
      'final T replacement;\n'
      'try {\n'
      '  if (!predicate(current)) {\n'
      '    return Result<T?, AppFailure>.ok(null);\n'
      '  }\n'
      '  replacement = next(current);\n'
      '  if (keyDigest !=\n'
      '      zfaPrincipalKeyDigest(\n'
      '        _descriptor,\n'
      '        _descriptor.zfaPrincipalKeyOf(replacement),\n'
      '      )) {\n'
      '    return Result<T?, AppFailure>.err(\n'
      '      AppFailure.storage(\n'
      '        message: '
      "'compareAndSet under \"\$key\" built a \${_descriptor.typeName} keyed elsewhere',\n"
      "        code: 'store.cas.key',\n"
      '      ),\n'
      '    );\n'
      '  }\n'
      '} on Object catch (error, stackTrace) {\n'
      '  return Result<T?, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "      code: 'store.cas.invalid',\n"
      '    ),\n'
      '  );\n'
      '}\n'
      'try {\n'
      '  _store.upsert<T>(_descriptor, replacement);\n'
      '  _notify();\n'
      '  return Result<T?, AppFailure>.ok(replacement);\n'
      '} on Object catch (error, stackTrace) {\n'
      '  // Restore the pre-image: RAM must never hold a change the write\n'
      '  // refused. Nothing can interleave here, so the pre-image is exact.\n'
      '  if (current == null) {\n'
      '    _store.delete<T>(_descriptor, key);\n'
      '  } else {\n'
      '    _store.upsert<T>(_descriptor, current);\n'
      '  }\n'
      '  return Result<T?, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "      code: 'store.cas.failed',\n"
      '    ),\n'
      '  );\n'
      '}';

  const String _currentPersistentCasBody =
      'try {\n'
      '  return await _serialized(key, () async {\n'
      '    final T? current;\n'
      '    final String keyDigest;\n'
      '    try {\n'
      '      keyDigest = zfaPrincipalKeyDigest(_descriptor, key);\n'
      '      current = zfaUntracked(() => _store.read<T>(_descriptor, key));\n'
      '    } on Object catch (error, stackTrace) {\n'
      '      return Result<T?, AppFailure>.err(\n'
      '        AppFailure.storage(\n'
      '          message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "          code: 'store.cas.unsupported',\n"
      '        ),\n'
      '      );\n'
      '    }\n'
      '    final T replacement;\n'
      '    try {\n'
      '      if (!predicate(current)) {\n'
      '        return Result<T?, AppFailure>.ok(null);\n'
      '      }\n'
      '      replacement = next(current);\n'
      '      if (keyDigest !=\n'
      '          zfaPrincipalKeyDigest(\n'
      '            _descriptor,\n'
      '            _descriptor.zfaPrincipalKeyOf(replacement),\n'
      '          )) {\n'
      '        return Result<T?, AppFailure>.err(\n'
      '          AppFailure.storage(\n'
      '            message: '
      "'compareAndSet under \"\$key\" built a \${_descriptor.typeName} keyed elsewhere',\n"
      "            code: 'store.cas.key',\n"
      '          ),\n'
      '        );\n'
      '      }\n'
      '    } on Object catch (error, stackTrace) {\n'
      '      return Result<T?, AppFailure>.err(\n'
      '        AppFailure.storage(\n'
      '          message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "          code: 'store.cas.invalid',\n"
      '        ),\n'
      '      );\n'
      '    }\n'
      '    try {\n'
      '      // Durable first: a refused write leaves the mirror untouched,\n'
      '      // so there is no pre-image to restore over a newer value.\n'
      '      await _persist(replacement);\n'
      '    } on Object catch (error, stackTrace) {\n'
      '      return Result<T?, AppFailure>.err(\n'
      '        AppFailure.storage(\n'
      '          message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "          code: 'store.cas.failed',\n"
      '        ),\n'
      '      );\n'
      '    }\n'
      '    _store.upsert<T>(_descriptor, replacement);\n'
      '    _notify();\n'
      '    return Result<T?, AppFailure>.ok(replacement);\n'
      '  });\n'
      '} on Object catch (error, stackTrace) {\n'
      '  return Result<T?, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "      code: 'store.cas.failed',\n"
      '    ),\n'
      '  );\n'
      '}';


/// Renders a body through the generator's real pipeline so the comparison is
/// byte-for-byte on the formatted result.
String _render(Code body) {
  final lib = Library(
    (b) => b.body.add(
      Method(
        (m) => m
          ..name = '_f'
          ..returns = refer('void')
          ..body = body,
      ),
    ),
  );
  return CodeBuilderFactory.emit(lib);
}

void main() {
  group('EmissionPatterns.cas*Body (string interpolation, #2501)', () {
    test('in-memory compareAndSet body is byte-identical to the current one', () {
      expect(
        _render(EmissionPatterns.casInMemoryBody()),
        _render(Code(_currentInMemoryCasBody)),
      );
    });

    test('persistent compareAndSet body is byte-identical to the current one', () {
      expect(
        _render(EmissionPatterns.casPersistentBody()),
        _render(Code(_currentPersistentCasBody)),
      );
    });
  });
}
