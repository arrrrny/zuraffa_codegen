import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

void main() {
  final plugin = ServicePlugin(
    services: [
      ServiceSpec(
        capability: 'Camera',
        methods: [
          ServiceMethodSpec(
            name: 'capture',
            inputs: [const PatternField(name: 'photoId', type: 'String')],
            outputType: 'Photo',
            kind: ServiceReturnKind.future,
          ),
        ],
      ),
    ],
  );

  test(
    'emits a pure abstract interface service with no Flutter import',
    () async {
      final op = (await plugin.plan(context())).operations.single;
      expect(op.path, 'lib/src/domain/services/camera_service.dart');
      expect(op.content, contains('abstract interface class CameraService'));
      expect(op.content, isNot(contains('package:flutter/')));
    },
  );

  test('an empty list plans no operations', () async {
    final plan = await ServicePlugin(services: const []).plan(context());
    expect(plan.operations, isEmpty);
  });
}
