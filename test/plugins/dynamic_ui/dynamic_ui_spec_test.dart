import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_spec.dart';

/// `DynamicUiSpec` normalizes a declarative node tree into a
/// `UiScreenDocument` wire map with deterministic `contractId`s
/// (zuraffa_codegen#637).
void main() {
  const spec = DynamicUiSpec(
    screenId: 'agent.workspace',
    title: 'Agent Workspace',
    directory: 'lib/src/presentation/dynamic_ui',
    root: {
      'nodeType': 'zfa_column_node',
      'key': 'workspace',
      'children': [
        {'nodeType': 'zfa_text_node', 'key': 'prompt', 'text': 'Ask'},
        {'nodeType': 'zfa_text_node', 'key': 'answer', 'text': 'Reply'},
      ],
    },
  );

  group('DynamicUiSpec — document', () {
    test('writes the v8 envelope', () {
      final document = spec.document();
      expect(document['screenId'], 'agent.workspace');
      expect(document['title'], 'Agent Workspace');
      expect(document['schemaVersion'], DynamicUiSpec.writerSchemaVersion);
      expect(document['initialLocalParams'], isEmpty);
      expect(document['root'], isA<Map<String, Object?>>());
    });

    test('derives contractIds from the parent path and the node key', () {
      final root = spec.document()['root'] as Map<String, Object?>;
      expect(root['contractId'], 'agent.workspace.workspace');
      final children = root['children'] as List;
      expect(
        (children[0] as Map)['contractId'],
        'agent.workspace.workspace.prompt',
      );
      expect(
        (children[1] as Map)['contractId'],
        'agent.workspace.workspace.answer',
      );
    });

    test('an explicit contractId wins over the derived one', () {
      const explicit = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {
          'nodeType': 'zfa_column_node',
          'contractId': 'agent.root',
          'children': [
            {'nodeType': 'zfa_text_node', 'contractId': 'agent.prompt'},
          ],
        },
      );
      final root = explicit.document()['root'] as Map<String, Object?>;
      expect(root['contractId'], 'agent.root');
      expect(
        ((root['children'] as List).single as Map)['contractId'],
        'agent.prompt',
      );
    });

    test('the generator-only key never reaches the document', () {
      final root = spec.document()['root'] as Map<String, Object?>;
      expect(root.containsKey('key'), isFalse);
    });

    test('a node without a nodeType is refused', () {
      const invalid = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {'contractId': 'agent.root'},
      );
      expect(invalid.document, throwsFormatException);
    });

    test('a duplicated contractId is refused', () {
      const invalid = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {
          'nodeType': 'zfa_column_node',
          'contractId': 'agent.same',
          'children': [
            {'nodeType': 'zfa_text_node', 'contractId': 'agent.same'},
          ],
        },
      );
      expect(invalid.document, throwsFormatException);
    });

    test('is deterministic and round-trips through JSON', () {
      final first = spec.screenJson();
      expect(first, spec.screenJson());
      final decoded = jsonDecode(first) as Map<String, Object?>;
      expect(decoded['screenId'], 'agent.workspace');
      expect(first.endsWith('\n'), isTrue);
    });
  });

  group('DynamicUiSpec — paths and registry', () {
    test('names both artifacts from the screen id', () {
      expect(
        spec.screenPath,
        'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
      );
      expect(
        spec.registryPath,
        'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
      );
      expect(spec.registryClass, 'AgentWorkspaceUiCodecRegistry');
    });

    test('maps every contractId to its nodeType in document order', () {
      expect(spec.codecs(), {
        'agent.workspace.workspace': 'zfa_column_node',
        'agent.workspace.workspace.prompt': 'zfa_text_node',
        'agent.workspace.workspace.answer': 'zfa_text_node',
      });
    });

    test('a digit-leading screen id yields an identifier registry class', () {
      const digitLeading = DynamicUiSpec(
        screenId: '9lives',
        title: 'Nine Lives',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {'nodeType': 'zfa_column_node'},
      );
      expect(digitLeading.registryClass, 'Screen9livesUiCodecRegistry');
      expect(
        RegExp('^[A-Za-z_][A-Za-z0-9_]*\$')
            .hasMatch(digitLeading.registryClass),
        isTrue,
      );
    });

    test('an explicit registry class name wins over the derived one', () {
      const named = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        registryClassName: 'CustomRegistry',
        root: {'nodeType': 'zfa_column_node'},
      );
      expect(named.registryClass, 'CustomRegistry');
    });

    test('an interactive node without enabled defaults it to true', () {
      const withInput = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {
          'nodeType': 'zfa_column_node',
          'children': [
            {'nodeType': 'interactive_ui_node', 'interactiveType': 'input'},
          ],
        },
      );
      final root = withInput.document()['root'] as Map<String, Object?>;
      final input = (root['children'] as List).single as Map;
      expect(input['enabled'], isTrue);
    });

    test('an interactive node keeps an explicit enabled value', () {
      const withInput = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {
          'nodeType': 'zfa_column_node',
          'children': [
            {
              'nodeType': 'interactive_ui_node',
              'interactiveType': 'button',
              'enabled': false,
            },
          ],
        },
      );
      final root = withInput.document()['root'] as Map<String, Object?>;
      final button = (root['children'] as List).single as Map;
      expect(button['enabled'], isFalse);
    });

    test('a layout node without children defaults it to an empty list', () {
      const specWithoutChildren = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {
          'nodeType': 'zfa_responsive_scaffold_node',
          'body': {'nodeType': 'zfa_column_node'},
        },
      );
      final root =
          specWithoutChildren.document()['root'] as Map<String, Object?>;
      expect(root['children'], isEmpty);
      expect((root['body'] as Map)['children'], isEmpty);
    });

    test('a collection node without items defaults it to an empty list', () {
      const withCollection = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {'nodeType': 'collection_ui_node'},
      );
      final root = withCollection.document()['root'] as Map<String, Object?>;
      expect(root['items'], isEmpty);
    });

    test('a slot node without slotName is refused', () {
      const withSlot = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {'nodeType': 'slot_ui_node'},
      );
      expect(withSlot.document, throwsFormatException);
    });

    test('an async boundary node without bind is refused', () {
      const withBoundary = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {'nodeType': 'async_boundary_ui_node'},
      );
      expect(withBoundary.document, throwsFormatException);
    });

    test('a slot node with a non-string slotName is refused', () {
      const withSlot = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {'nodeType': 'slot_ui_node', 'slotName': 42},
      );
      expect(withSlot.document, throwsFormatException);
    });

    test('an async boundary node with a non-string bind is refused', () {
      const withBoundary = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {'nodeType': 'async_boundary_ui_node', 'bind': 7},
      );
      expect(withBoundary.document, throwsFormatException);
    });

    test('a generation error names the offending node contractId', () {
      const withBadInput = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {
          'nodeType': 'zfa_column_node',
          'children': [
            {
              'nodeType': 'interactive_ui_node',
              'interactiveType': 'input',
              'enabled': 'yes',
            },
          ],
        },
      );
      expect(
        withBadInput.document,
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('agent.workspace.root.children.interactive-ui-node'),
          ),
        ),
      );
    });

    test('an interactive input directly under a row is wrapped in a flexed '
        'column', () {
      // `layoutChildren` honors flex only for LayoutUiNode children, so an
      // expanding input under a Row is laid out with an infinite width and
      // asserts (zuraffa_codegen#648).
      const rowWithInput = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {
          'nodeType': 'zfa_row_node',
          'children': [
            {
              'nodeType': 'interactive_ui_node',
              'interactiveType': 'input',
              'key': 'prompt',
            },
          ],
        },
      );
      final root = rowWithInput.document()['root'] as Map<String, Object?>;
      final wrapper = (root['children'] as List).single as Map;
      expect(wrapper['nodeType'], 'zfa_column_node');
      expect(wrapper['flex'], 1);
      expect(wrapper['contractId'], 'agent.workspace.root.prompt.flex');
      final input = (wrapper['children'] as List).single as Map;
      expect(input['nodeType'], 'interactive_ui_node');
      expect(input['contractId'], 'agent.workspace.root.prompt.flex.prompt');
    });

    test('a non-expanding interactive node under a row is not wrapped', () {
      const rowWithButton = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {
          'nodeType': 'zfa_row_node',
          'children': [
            {'nodeType': 'interactive_ui_node', 'interactiveType': 'button'},
          ],
        },
      );
      final root = rowWithButton.document()['root'] as Map<String, Object?>;
      final child = (root['children'] as List).single as Map;
      expect(child['nodeType'], 'interactive_ui_node');
    });

    test('an interactive input under a column is not wrapped', () {
      const columnWithInput = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {
          'nodeType': 'zfa_column_node',
          'children': [
            {'nodeType': 'interactive_ui_node', 'interactiveType': 'input'},
          ],
        },
      );
      final root = columnWithInput.document()['root'] as Map<String, Object?>;
      final child = (root['children'] as List).single as Map;
      expect(child['nodeType'], 'interactive_ui_node');
    });

    test('a contractId inside an opaque data map is not a node id', () {
      const withDataMap = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'lib/src/presentation/dynamic_ui',
        root: {
          'nodeType': 'zfa_column_node',
          'key': 'workspace',
          'props': {'contractId': 'agent.workspace.workspace', 'color': 'red'},
        },
      );
      // The props map is copied verbatim and is never a node, so its
      // contractId does not collide with the root's derived id.
      expect(withDataMap.document, returnsNormally);
    });
  });
}
