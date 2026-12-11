import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/core/transaction/transaction_result.dart';

void main() {
  group('TransactionResult', () {
    test('defaults conflicts and errors to empty lists', () {
      const result = TransactionResult(
        success: true,
        dryRun: false,
        operations: [],
      );
      expect(result.success, isTrue);
      expect(result.dryRun, isFalse);
      expect(result.operations, isEmpty);
      expect(result.conflicts, isEmpty);
      expect(result.errors, isEmpty);
    });

    test('carries the operations in plan order', () {
      final operations = [
        FileOperation.create(path: 'a.dart', content: 'a'),
        FileOperation.create(path: 'b.dart', content: 'b'),
      ];
      final result = TransactionResult(
        success: true,
        dryRun: true,
        operations: operations,
      );
      expect(result.operations.map((o) => o.path), ['a.dart', 'b.dart']);
      expect(result.dryRun, isTrue);
    });

    test('a refused result carries conflicts or errors', () {
      const result = TransactionResult(
        success: false,
        dryRun: false,
        operations: [],
        conflicts: ['a.dart: exists'],
        errors: ['b.dart: format failed'],
      );
      expect(result.success, isFalse);
      expect(result.conflicts, ['a.dart: exists']);
      expect(result.errors, ['b.dart: format failed']);
    });
  });
}
