import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

void main() {
  final methods = [
    ServiceMethodSpec(
      name: 'capture',
      inputs: [const PatternField(name: 'photoId', type: 'String')],
      outputType: 'Photo',
      kind: ServiceReturnKind.future,
    ),
  ];
  final plugin = ProviderPlugin(
    providers: [
      ProviderSpec(
        driver: 'AvFoundation',
        capability: 'Camera',
        methods: methods,
      ),
      ProviderSpec(driver: 'CameraX', capability: 'Camera', methods: methods),
    ],
  );

  test('emits one final provider per driver in data/providers', () async {
    final ops = (await plugin.plan(context())).operations;
    final paths = ops.map((o) => o.path).toSet();
    expect(
      paths,
      contains('lib/src/data/providers/av_foundation_camera_provider.dart'),
    );
    expect(
      paths,
      contains('lib/src/data/providers/camera_x_camera_provider.dart'),
    );
  });

  test('a provider implements the capability service', () async {
    final ops = (await plugin.plan(context())).operations;
    final av = ops.firstWhere((o) => o.path.contains('av_foundation'));
    expect(
      av.content,
      contains(
        'final class AvFoundationCameraProvider implements CameraService',
      ),
    );
  });

  test(
    'adding a second provider does not touch domain/services or usecases',
    () async {
      final ops = (await plugin.plan(context())).operations;
      for (final op in ops) {
        expect(op.path, startsWith('lib/src/data/providers/'));
        expect(op.path, isNot(contains('domain/services')));
        expect(op.path, isNot(contains('domain/usecases')));
      }
    },
  );

  test('an empty list plans no operations', () async {
    final plan = await ProviderPlugin(providers: const []).plan(context());
    expect(plan.operations, isEmpty);
  });
}
