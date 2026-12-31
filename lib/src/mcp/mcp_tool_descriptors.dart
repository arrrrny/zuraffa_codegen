/// The MCP tool catalog: every tool descriptor the server advertises.
///
/// Split out of `zfa_mcp_server.dart` (module-size ceiling): a descriptor is
/// static wire data, so it lives beside the server instead of inside it.
library;

/// The JSON Schema descriptors of the tools [ZfaMcpServer] serves itself.
abstract final class McpToolDescriptors {
  static Map<String, Object?> catalog() => {
    'name': 'zuraffa_catalog',
    'description':
        'List every symbol the generator can emit (entities, fields, '
        'repositories, datasources, services, providers, routes, '
        'contractIds) as one deterministic JSON payload.',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'input': {
          'type': 'object',
          'description':
              'The resolved symbol inputs; omit for an empty catalog.',
          'properties': {
            'entities': {'type': 'array'},
            'services': {'type': 'array'},
            'providers': {'type': 'array'},
            'routes': {'type': 'array'},
          },
        },
      },
    },
  };

  static Map<String, Object?> make() => {
    'name': 'zuraffa_make',
    'description':
        'Run one atomic, chainable make: plan every step, order by capability, '
        'and commit the whole chain in a single transaction. The same seam '
        '`zfa make` and the build.yaml builder drive. Set "check" to verify '
        'in an ephemeral sandbox without writing, or "dryRun" to plan only.',
    'inputSchema': {
      'type': 'object',
      'required': ['steps'],
      'properties': {
        'steps': {
          'type': 'array',
          'description': 'The chain: each entry is {"plugin","target","spec"}.',
          'items': {
            'type': 'object',
            'properties': {
              'plugin': {'type': 'string'},
              'target': {'type': 'string'},
              'spec': {'type': 'object'},
            },
          },
        },
        'root': {
          'type': 'string',
          'description': 'The project root the make runs against.',
        },
        'check': {'type': 'boolean'},
        'dryRun': {'type': 'boolean'},
        'withDeps': {'type': 'boolean'},
      },
    },
  };

  static Map<String, Object?> xrayStore() => {
    'name': 'xray_query_store',
    'description':
        'Query the LIVE ZfaStore records of one entity type in a running app '
        'over its Dart VM service — filtered, ordered and sliced by the typed '
        'query the app evaluates.',
    'inputSchema': {
      'type': 'object',
      'required': ['store'],
      'properties': {
        'store': {
          'type': 'string',
          'description': 'The entity type name to query, e.g. "Product".',
        },
        'where': {
          'type': 'array',
          'description':
              'Predicates every record must satisfy (logical AND), as the '
              'kernel emits them: {"field":"/price","op":"lt","value":100}.',
          'items': {'type': 'object'},
        },
        'orderBy': {
          'type': 'array',
          'description':
              'Orderings applied in sequence: '
              '{"field":"/price","descending":true}.',
          'items': {'type': 'object'},
        },
        'limit': {
          'type': 'integer',
          'description': 'The maximum number of records returned.',
        },
        'offset': {
          'type': 'integer',
          'description': 'The number of leading matches skipped.',
        },
      },
    },
  };

  static Map<String, Object?> xrayIntent() => {
    'name': 'xray_dispatch_intent',
    'description':
        'Dispatch a @ZorphyIntent in a running app over its Dart VM service '
        'and report the app\'s own verdict — accepted, with the use case\'s '
        'data, or rejected with the fromWire reason.',
    'inputSchema': {
      'type': 'object',
      'required': ['intent'],
      'properties': {
        'intent': {
          'type': 'string',
          'description':
              'The intent class name the app registers, e.g. '
              '"AddToCart".',
        },
        'arguments': {
          'type': 'object',
          'description':
              'The intent payload, decoded by the intent\'s own fromWire on '
              'the app side.',
        },
      },
    },
  };

  static Map<String, Object?> generateUseCase() => {
    'name': 'zfa_generate_usecase',
    'description':
        'Emit a standard ZfaUseCase or a durable ZfaDurableUseCase plus its '
        'register<Task>DurableTask helper, as formatted Dart source. A durable '
        'identity that would not replay deterministically is refused with the '
        'ZFA009 finding and its --> fix: hint instead of being written.',
    'inputSchema': {
      'type': 'object',
      'required': ['name', 'inputType', 'outputType'],
      'properties': {
        'name': {
          'type': 'string',
          'description':
              'The use case base name in PascalCase, e.g. "OrderCheckout"; '
              '`UseCase` is appended when absent.',
        },
        'inputType': {
          'type': 'string',
          'description': 'The input model type, e.g. "OrderCheckoutInput".',
        },
        'outputType': {
          'type': 'string',
          'description': 'The output model type, e.g. "OrderReceipt".',
        },
        'isDurable': {
          'type': 'boolean',
          'description':
              'Emit a checkpointed ZfaDurableUseCase instead of a plain '
              'ZfaUseCase (default: false).',
        },
        'taskVersion': {
          'type': 'integer',
          'description': 'The durable task version, >= 1 (default: 1).',
        },
        'imports': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'Extra library URIs the emitted file imports.',
        },
        'dependencies': {
          'type': 'array',
          'description':
              'Constructor-injected interfaces, each {"type": "...", "name": '
              '"..."}; the type must not end in `Impl`.',
          'items': {
            'type': 'object',
            'properties': {
              'type': {'type': 'string'},
              'name': {'type': 'string'},
            },
            'required': ['type', 'name'],
          },
        },
        'executeExpression': {
          'type': 'string',
          'description':
              'A standard use case\'s execute body, e.g. '
              '"orderRepository.findById(input.orderId, context)".',
        },
        'identityFields': {
          'type': 'array',
          'items': {'type': 'string'},
          'description':
              'Intent property names folded into a durable task\'s '
              'extractIdentity, e.g. ["tenantId", "orderId"].',
        },
        'identityExpression': {
          'type': 'string',
          'description':
              'A hand-written extractIdentity over `input`, overriding '
              'identityFields; must be deterministic across replays.',
        },
        'phases': {
          'type': 'array',
          'description': 'The checkpointed phases of a durable use case.',
          'items': {
            'type': 'object',
            'required': [
              'name',
              'inputType',
              'outputType',
              'executeExpression',
            ],
            'properties': {
              'name': {'type': 'string'},
              'inputType': {'type': 'string'},
              'outputType': {'type': 'string'},
              'executeExpression': {
                'type': 'string',
                'description':
                    'The phase execute body over (phaseInput, runtime), or a '
                    'full closure.',
              },
              'decodeInputExpression': {
                'type': 'string',
                'description':
                    'A hand-written phase-input decode over the raw wire.',
              },
              'encodeInputExpression': {
                'type': 'string',
                'description':
                    'A hand-written phase-input encode back to the raw wire.',
              },
              'decodeOutputExpression': {
                'type': 'string',
                'description':
                    'A hand-written phase-output decode from the raw wire.',
              },
              'encodeOutputExpression': {
                'type': 'string',
                'description':
                    'A hand-written phase-output encode to the raw wire.',
              },
            },
          },
        },
        'outputPath': {
          'type': 'string',
          'description':
              'Write the source here (resolved against the server\'s working '
              'directory) and report the absolute path as writtenPath.',
        },
        'registryHelperName': {
          'type': 'string',
          'description':
              'The name of the generated register<Task>DurableTask helper, '
              'e.g. "registerOrderCheckout".',
        },
        'decodeInitialInputExpression': {
          'type': 'string',
          'description':
              'A hand-written initial-input decode, e.g. '
              '"OrderInput.fromWire(wire, mode: ZorphyWireMode.strict)".',
        },
        'encodeInitialInputExpression': {
          'type': 'string',
          'description':
              'A hand-written initial-input encode, e.g. '
              '"input.toWire()".',
        },
        'decodeFinalOutputExpression': {
          'type': 'string',
          'description':
              'A hand-written final-output decode, e.g. '
              '"OrderReceipt.fromWire(wire, mode: ZorphyWireMode.strict)".',
        },
      },
    },
  };

  static Map<String, Object?> generateBootstrap() => {
    'name': 'zfa_generate_bootstrap',
    'description':
        'Emit an AppBootstrap composition root that opens one durable storage '
        'backend, registers the given durable tasks and exposes the '
        'ZfaTaskRunner plus resumeAll() for crash recovery.',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'className': {
          'type': 'string',
          'description':
              'The emitted class name (default: "AppBootstrap"); must not end '
              'in `Impl`.',
        },
        'backend': {
          'type': 'string',
          'enum': ['sqlite', 'jsonl', 'in_memory'],
          'description': 'The storage backend to open (default: "sqlite").',
        },
        'tasks': {
          'type': 'array',
          'description': 'The durable tasks to register.',
          'items': {
            'type': 'object',
            'required': ['taskName'],
            'properties': {
              'taskName': {
                'type': 'string',
                'description': 'The task name the registry hydrates by.',
              },
              'useCaseType': {
                'type': 'string',
                'description':
                    'The durable use case type (default: "<taskName>UseCase").',
              },
              'registerFunction': {
                'type': 'string',
                'description':
                    'Overrides the register<Task>DurableTask helper name.',
              },
              'parameterName': {
                'type': 'string',
                'description': 'Overrides the open() parameter name.',
              },
            },
          },
        },
        'embedStorage': {
          'type': 'boolean',
          'description':
              'Prepend the backend\'s own storage class source so the file is '
              'self-contained (default: false).',
        },
        'imports': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'Extra library URIs, e.g. the durable use case files.',
        },
        'outputPath': {
          'type': 'string',
          'description':
              'Write the source here and report the absolute path as '
              'writtenPath.',
        },
      },
    },
  };

  static Map<String, Object?> proofCheck() => {
    'name': 'zfa_proof_check',
    'description':
        'Run the zfa proof check chain over a project — boundary audit '
        '(including the ZFA009 durable identity rule), receipt drift, missing '
        'receipts and version skew — and answer the structured ProofReport. '
        'A failing project is an isError result carrying every diagnostic and '
        'its --> fix: hint.',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'projectPath': {
          'type': 'string',
          'description':
              'The Dart/Flutter project root to check; relative paths resolve '
              'against the server\'s working directory (default: that '
              'directory).',
        },
        'strict': {
          'type': 'boolean',
          'description':
              'Grade ZFA009 as a hard violation instead of a warning '
              '(default: false).',
        },
      },
    },
  };
}
