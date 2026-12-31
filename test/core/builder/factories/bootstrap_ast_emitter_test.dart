import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

/// The pure `code_builder` `AppBootstrap` emitter behind the
/// `zfa_generate_bootstrap` MCP tool (action plan 24, #79).
void main() {
  const emitter = BootstrapAstEmitter();

  /// The emitted source must parse as a compilation unit with no errors.
  void expectValidDart(String source) {
    expect(
      parseString(content: source, throwIfDiagnostics: false).errors,
      isEmpty,
      reason: 'emitted bootstrap must be syntactically valid',
    );
  }

  group('BootstrapAstEmitter', () {
    test('emits a final AppBootstrap with storage, registry and register()', () {
      final code = emitter.emit(
        const BootstrapSpec(
          className: 'AppBootstrap',
          backend: BootstrapStorageBackend.sqlite,
          tasks: [
            BootstrapTaskRegistrationSpec(
              taskName: 'OrderCheckout',
              useCaseType: 'OrderCheckoutUseCase',
              parameterName: 'orderCheckoutUseCase',
              registerFunction: 'registerOrderCheckoutDurableTask',
            ),
          ],
          imports: ['usecases/order_checkout_usecase.g.dart'],
        ),
      );

      expect(code, contains('final class AppBootstrap'));
      expect(code, contains('SqliteDurableStorage'));
      expect(code, contains('final ZfaTaskRegistry registry;'));
      // The registry is instantiated, never referenced as a bare type literal.
      expect(code, contains('final registry = ZfaTaskRegistry();'));
      // ONE runner, minted by `open`; the constructor receives it, so the
      // use cases (built on it) and the recovery sweep share one storage.
      expect(
        code,
        contains(
          'final runner = ZfaTaskRunner(\n'
          '        storage: storage,\n'
          '        registry: registry,\n'
          '        ownerId: owner,\n'
          '      );',
        ),
      );
      // One owner for the process, supplied by the host: the runner never
      // invents a per-call identity (#347).
      expect(code, isNot(contains('implements IdempotencyOwnerService')));
      expect(code, contains('final owner = ownerId ?? pid.toString();'));
      // The constructor receives that same runner (as a `this.` parameter)
      // and stores it, ahead of the use cases built on it.
      expect(code, contains('this.runner,'));
      expect(
        code,
        contains(
          'return AppBootstrap._(\n'
          '        storage,\n'
          '        registry,\n'
          '        runner,\n'
          '        orderCheckoutUseCase,\n'
          '        registerTasks: registerTasks,',
        ),
      );
      // Exactly ONE runner is ever constructed — in `open`. The constructor
      // only receives it, so a second runner (and with it a second storage
      // the recovery sweep cannot see) is unrepresentable.
      expect('ZfaTaskRunner('.allMatches(code).length, 1);
      expect(
        code,
        contains("import 'usecases/order_checkout_usecase.g.dart';"),
      );
      expect(
        code,
        contains(
          'registerOrderCheckoutDurableTask(registry, orderCheckoutUseCase);',
        ),
      );
      // `resumeAll` takes the recovery context and returns the runner's
      // recovery outcomes.
      expect(
        code,
        contains(
          'Future<List<ZfaTaskResumeOutcome>> resumeAll(ZfaContext context)',
        ),
      );
      expect(code, contains('return runner.resumeAll(context);'));
      // `resumeDue` is the scheduled half beside it: a waiting task resumes
      // when its retry is due, bounded by the caller's pool.
      expect(
        code,
        contains(
          'Future<List<ZfaTaskResumeOutcome>> resumeDue(\n'
          '    ZfaContext context, {\n'
          '    ZfaPool? pool,\n'
          '  })',
        ),
      );
      expect(code, contains('return runner.resumeDue(context, pool: pool);'));
      // `close()` forwards the storage backend's own close future.
      expect(code, contains('return storage.close();'));
      expectValidDart(code);
    });

    test('emits each backend with its own storage class name', () {
      for (final backend in DurableStorageBackend.values) {
        final code = emitter.emit(
          BootstrapSpec(
            className: 'AppBootstrap',
            backend: BootstrapStorageBackend.fromDurable(backend),
          ),
        );
        expect(
          code,
          contains(DurableStorageFactory().className(backend)),
          reason: '$backend',
        );
        expectValidDart(code);
      }

      final inMemory = emitter.emit(
        const BootstrapSpec(
          className: 'AppBootstrap',
          backend: BootstrapStorageBackend.inMemory,
        ),
      );
      expect(inMemory, contains('InMemoryTaskStorage'));
      expectValidDart(inMemory);
    });

    test('resolves the storage class name per backend', () {
      const spec = BootstrapSpec(backend: BootstrapStorageBackend.jsonl);
      expect(spec.resolvedStorageClassName, 'JsonlDurableStorage');
      expect(
        const BootstrapSpec(backend: BootstrapStorageBackend.sqlite)
            .resolvedStorageClassName,
        'SqliteDurableStorage',
      );
      expect(
        const BootstrapSpec(backend: BootstrapStorageBackend.inMemory)
            .resolvedStorageClassName,
        'InMemoryTaskStorage',
      );
      expect(
        const BootstrapSpec(
          backend: BootstrapStorageBackend.sqlite,
          storageClassName: 'CustomStorage',
        ).resolvedStorageClassName,
        'CustomStorage',
      );
    });

    test('rejects an *Impl className and an *Impl storageClassName', () {
      expect(
        () => emitter.emit(const BootstrapSpec(className: 'AppBootstrapImpl')),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('Impl'),
          ),
        ),
      );
      expect(
        () => emitter.emit(
          const BootstrapSpec(storageClassName: 'SqliteStorageImpl'),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects a className that is not a PascalCase identifier', () {
      expect(
        () => emitter.emit(const BootstrapSpec(className: 'appBootstrap')),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects a task whose use case type ends with Impl', () {
      expect(
        () => emitter.emit(
          const BootstrapSpec(
            tasks: [
              BootstrapTaskRegistrationSpec(
                taskName: 'Checkout',
                useCaseType: 'CheckoutUseCaseImpl',
                parameterName: 'checkout',
                registerFunction: 'registerCheckoutDurableTask',
              ),
            ],
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test(
      'defaults the parameter name to lowerCamelCase of the use case type',
      () {
        final code = emitter.emit(
          const BootstrapSpec(
            tasks: [
              BootstrapTaskRegistrationSpec(
                taskName: 'OrderCheckout',
                useCaseType: 'OrderCheckoutUseCase',
              ),
            ],
          ),
        );
        // The formatter wraps the parameter list, so pin the two halves the
        // contract is about: the FACTORY type (takes a runner, returns the
        // use case) and the factory's name. The old shape took the use case
        // itself, pre-built on some foreign runner.
        expect(
          code,
          contains(
            'required OrderCheckoutUseCase Function(ZfaTaskRunner)\n'
            '    createOrderCheckoutUseCase,',
          ),
        );
        expect(
          code,
          isNot(contains('required OrderCheckoutUseCase orderCheckoutUseCase')),
        );
        expect(
          code,
          contains(
            'final orderCheckoutUseCase = '
            'createOrderCheckoutUseCase(runner);',
          ),
        );
        expect(code, isNot(contains('ordercheckoutusecase')));
        expect(
          code,
          contains(
            'registerOrderCheckoutDurableTask(registry, orderCheckoutUseCase);',
          ),
        );
        expectValidDart(code);
      },
    );

    test('the in-memory backend opens no file and needs no close', () {
      final code = emitter.emit(
        const BootstrapSpec(backend: BootstrapStorageBackend.inMemory),
      );
      // `open` takes only named arguments, so its parameter list opens on `{`.
      expect(code, contains('static Future<AppBootstrap> open({'));
      expect(code, isNot(contains('File file')));
      expect(code, isNot(contains('storage.close()')));
      expectValidDart(code);
    });

    test('emits byte-identical output for the same spec', () {
      const spec = BootstrapSpec(
        className: 'AppBootstrap',
        backend: BootstrapStorageBackend.jsonl,
        tasks: [
          BootstrapTaskRegistrationSpec(
            taskName: 'Sync',
            useCaseType: 'SyncUseCase',
            parameterName: 'sync',
            registerFunction: 'registerSyncDurableTask',
          ),
        ],
      );
      expect(emitter.emit(spec), emitter.emit(spec));
    });

    test('embeds the storage backend source when embedStorage is true', () {
      final embedded = emitter.emit(
        const BootstrapSpec(
          className: 'AppBootstrap',
          backend: BootstrapStorageBackend.sqlite,
          embedStorage: true,
        ),
      );
      final plain = emitter.emit(
        const BootstrapSpec(
          className: 'AppBootstrap',
          backend: BootstrapStorageBackend.sqlite,
        ),
      );

      expect(embedded, contains('final class SqliteDurableStorage'));
      expect(plain, isNot(contains('final class SqliteDurableStorage')));
      expect(embedded, contains('final class AppBootstrap'));
      // One merged library: every directive precedes every declaration, so
      // the embedded file is valid Dart rather than two libraries stapled
      // together.
      expectValidDart(embedded);
      final firstDeclaration = embedded.indexOf('final class ');
      final lastDirective = embedded.lastIndexOf("import '");
      expect(lastDirective, lessThan(firstDeclaration));
    });

    group('durable bootstrap failure and collision guards', () {
      test('closes storage and rethrows when a task factory throws', () {
        final code = emitter.emit(
          const BootstrapSpec(
            className: 'AppBootstrap',
            backend: BootstrapStorageBackend.sqlite,
            tasks: [
              BootstrapTaskRegistrationSpec(
                taskName: 'OrderCheckout',
                useCaseType: 'OrderCheckoutUseCase',
                parameterName: 'orderCheckoutUseCase',
                registerFunction: 'registerOrderCheckoutDurableTask',
              ),
            ],
            imports: ['usecases/order_checkout_usecase.g.dart'],
          ),
        );

        final storageOpen = code.indexOf(
          'final storage = await SqliteDurableStorage.open(file);',
        );
        final tryBlock = code.indexOf('try {');
        final factoryCall = code.indexOf(
          'final orderCheckoutUseCase = createOrderCheckoutUseCase(runner);',
        );
        final constructorCall = code.indexOf('return AppBootstrap._(');
        final catchBlock = code.indexOf('} on Object {');
        final closeCall = code.indexOf('await storage.close();');
        final rethrowIdx = code.indexOf('rethrow;');

        expect(storageOpen, greaterThan(-1));
        // The guard wraps post-open setup only: the storage open sits outside
        // it, so a failure while opening never closes an unopened storage.
        expect(tryBlock, greaterThan(storageOpen));
        // Every post-open step that can throw is inside the guard, before the
        // catch: the factory build and the bootstrap construction (whose
        // registerTasks body registers the tasks and can throw too).
        expect(factoryCall, greaterThan(tryBlock));
        expect(constructorCall, greaterThan(tryBlock));
        expect(catchBlock, greaterThan(constructorCall));
        // The catch releases the single-owner lock and rethrows so the
        // failure surfaces to the caller unchanged.
        expect(closeCall, greaterThan(catchBlock));
        expect(rethrowIdx, greaterThan(closeCall));
        expectValidDart(code);
      });

      test(
        'leaves the in-memory backend open unguarded (no file, no lock)',
        () {
          final code = emitter.emit(
            const BootstrapSpec(
              className: 'AppBootstrap',
              backend: BootstrapStorageBackend.inMemory,
            ),
          );
          // The in-memory storage holds no file lock, so the close-on-failure
          // guard must not be emitted for it — existing behavior unchanged.
          expect(code, isNot(contains('try {')));
          expect(code, isNot(contains('on Object')));
          expect(code, isNot(contains('await storage.close();')));
          expectValidDart(code);
        },
      );

      test('rejects two tasks sharing a parameter name', () {
        expect(
          () => emitter.emit(
            BootstrapSpec(
              className: 'AppBootstrap',
              backend: BootstrapStorageBackend.sqlite,
              tasks: [
                BootstrapTaskRegistrationSpec(
                  taskName: 'Alpha',
                  useCaseType: 'AlphaUseCase',
                  parameterName: 'shared',
                  registerFunction: 'registerAlphaDurableTask',
                ),
                BootstrapTaskRegistrationSpec(
                  taskName: 'Beta',
                  useCaseType: 'BetaUseCase',
                  parameterName: 'shared',
                  registerFunction: 'registerBetaDurableTask',
                ),
              ],
            ),
          ),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.message,
              'message',
              contains('shared'),
            ),
          ),
        );
      });

      test('rejects reserved parameter names that collide with emitted identifiers', () {
        const reserved = <String>[
          'storage',
          'registry',
          'runner',
          'owner',
          'ownerId',
          'file',
          'registerTasks',
        ];
        for (final name in reserved) {
          expect(
            () => emitter.emit(
              BootstrapSpec(
                className: 'AppBootstrap',
                backend: BootstrapStorageBackend.sqlite,
                tasks: [
                  BootstrapTaskRegistrationSpec(
                    taskName: 'OrderCheckout',
                    useCaseType: 'OrderCheckoutUseCase',
                    parameterName: name,
                    registerFunction: 'registerOrderCheckoutDurableTask',
                  ),
                ],
              ),
            ),
            throwsA(
              isA<ArgumentError>().having(
                (e) => e.message,
                'message',
                contains(name),
              ),
            ),
            reason: 'reserved parameter "$name" must be rejected',
          );
        }
      });

      test(
        'accepts distinct parameter and factory names (no over-rejection)',
        () {
          final code = emitter.emit(
            const BootstrapSpec(
              className: 'AppBootstrap',
              backend: BootstrapStorageBackend.sqlite,
              tasks: [
                BootstrapTaskRegistrationSpec(
                  taskName: 'Alpha',
                  useCaseType: 'AlphaUseCase',
                  parameterName: 'alphaUseCase',
                  registerFunction: 'registerAlphaDurableTask',
                ),
                BootstrapTaskRegistrationSpec(
                  taskName: 'Beta',
                  useCaseType: 'BetaUseCase',
                  parameterName: 'betaUseCase',
                  registerFunction: 'registerBetaDurableTask',
                ),
              ],
              imports: [
                'usecases/alpha_usecase.g.dart',
                'usecases/beta_usecase.g.dart',
              ],
            ),
          );
          expect(
            code,
            contains('final alphaUseCase = createAlphaUseCase(runner);'),
          );
          expect(
            code,
            contains('final betaUseCase = createBetaUseCase(runner);'),
          );
          expectValidDart(code);
        },
      );

      test('still rejects duplicate task names', () {
        expect(
          () => emitter.emit(
            const BootstrapSpec(
              className: 'AppBootstrap',
              backend: BootstrapStorageBackend.sqlite,
              tasks: [
                BootstrapTaskRegistrationSpec(
                  taskName: 'Alpha',
                  useCaseType: 'AlphaUseCase',
                  parameterName: 'alphaUseCase',
                  registerFunction: 'registerAlphaDurableTask',
                ),
                BootstrapTaskRegistrationSpec(
                  taskName: 'Alpha',
                  useCaseType: 'BetaUseCase',
                  parameterName: 'betaUseCase',
                  registerFunction: 'registerBetaDurableTask',
                ),
              ],
            ),
          ),
          throwsA(isA<ArgumentError>()),
        );
      });
    });
  });
}
