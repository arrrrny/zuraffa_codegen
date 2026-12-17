import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';

void main() {
  group('ProofChainModels', () {
    test('a result is ok only on the clean exit code', () {
      const clean = ProofChainResult(
        exitCode: ProofChainRunner.exitClean,
        report: 'proof: clean',
      );
      const drifted = ProofChainResult(
        exitCode: 1,
        report: 'proof: drift\n--> fix: regenerate the receipt',
      );

      expect(clean.ok, isTrue);
      expect(drifted.ok, isFalse);
    });

    test('a parsed receipt round-trips through its wire codec', () {
      const receipt = ProofReceipt(
        artifact: 'lib/src/app/app_manifest.dart',
        sha256: 'abc123',
        version: '8.0.0',
        receiptPath: '.zfa/receipts/lib__src__app__app_manifest.json',
      );

      final decoded = ProofReceipt.fromWire(receipt.toWire()).getOrThrow();

      expect(decoded.artifact, receipt.artifact);
      expect(decoded.sha256, receipt.sha256);
      expect(decoded.version, receipt.version);
      expect(decoded, receipt);
    });
  });
}
