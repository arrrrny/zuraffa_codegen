// zci-manifest-check: ignore-file — emitter template — carries the proof.v2 header template it emits
/// The Layer 3 transport-axis factory (ZCG-011 / issue #105).
///
/// [LinkFactory] consumes the kernel's [ZfaLinkDescriptor] (`inProcess`,
/// `isolate`, `socket`) and emits the three `ZfaLink` transport implementations
/// for Layer 3 (`package:zuraffa`):
/// - `lib/src/link/in_process_zfa_link.dart`
/// - `lib/src/link/isolate_zfa_link.dart`
/// - `lib/src/link/socket_zfa_link.dart`
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`), byte-deterministic,
/// and every emitted transport propagates the `ZfaContext` cancellation token
/// and `Deadline` budget (via `ZfaContext.throwIfCancelled`) and a
/// `StreamBackpressurePolicy` (`dropOldest` / `dropLatest` / `failOnOverflow`)
/// across the isolate and socket boundaries.
library;

import 'package:code_builder/code_builder.dart';
// WORKAROUND(zorphy-field-collision): https://github.com/arrrrny/zuraffa/issues/2618 — .workarounds/zorphy-field-collision/workaround.md
// zuraffa_core 8.0.0-dev.68's barrel re-exports zorphy_annotation, whose Field
// collides with code_builder's Field; these emitters build with code_builder's Field.
import 'package:zuraffa_core/zuraffa_core.dart' hide Field;

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

/// The deterministic Layer 3 link factory (ZCG-011 / issue #105).
final class LinkFactory {
  /// Creates a link factory.
  const LinkFactory();

  /// Plans the link transport files in sorted path order.
  List<FileOperation> emit({
    required String coreVersion,
    List<ZfaLinkDescriptor> transports = ZfaLinkDescriptor.values,
  }) {
    final files = <String, String>{
      for (final transport in transports)
        'lib/src/link/${_moduleStem(transport)}_zfa_link.dart': _emitLink(
          coreVersion,
          transport,
        ),
    };
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The snake_case module stem for [transport].
  String _moduleStem(ZfaLinkDescriptor transport) => switch (transport) {
    ZfaLinkDescriptor.inProcess => 'in_process',
    ZfaLinkDescriptor.isolate => 'isolate',
    ZfaLinkDescriptor.socket => 'socket',
  };

  /// The transport class name for [transport].
  ///
  /// The isolate and socket wrappers carry the `Adapter` suffix because the
  /// kernel exports its own `IsolateZfaLink` / `SocketZfaLink` from
  /// `runtime.dart`: a same-named Layer 3 class makes the fully re-exporting
  /// `lib/zuraffa.dart` an `ambiguous_export` (#553). The in-process wrapper
  /// has no kernel namesake (`InMemoryZfaLink` is the kernel class), so it
  /// keeps its original name.
  String _className(ZfaLinkDescriptor transport) => switch (transport) {
    ZfaLinkDescriptor.inProcess => 'InProcessZfaLink',
    ZfaLinkDescriptor.isolate => 'IsolateZfaLinkAdapter',
    ZfaLinkDescriptor.socket => 'SocketZfaLinkAdapter',
  };

  /// The core concrete transport the emitted adapter delegates to.
  String _delegateType(ZfaLinkDescriptor transport) => switch (transport) {
    ZfaLinkDescriptor.inProcess => 'InMemoryZfaLink',
    ZfaLinkDescriptor.isolate => 'IsolateZfaLink',
    ZfaLinkDescriptor.socket => 'SocketZfaLink',
  };

  /// The directives the emitted file imports, in deterministic order.
  List<Directive> _imports(ZfaLinkDescriptor transport) => [
    if (transport != ZfaLinkDescriptor.inProcess)
      Directive.import('dart:async'),
    if (transport == ZfaLinkDescriptor.isolate)
      Directive.import('dart:isolate'),
    if (transport == ZfaLinkDescriptor.socket) Directive.import('dart:io'),
    Directive.import(_zuraffaCoreUrl, as: 'core'),
    Directive.import(_zorphyAnnotationUrl),
  ];

  /// Emits one `final class <ClassName>ZfaLink<T> implements core.ZfaLink<T>`.
  String _emitLink(String coreVersion, ZfaLinkDescriptor transport) {
    final className = _className(transport);
    final delegate = _delegateType(transport);
    final spec = Library((lib) {
      lib.directives.addAll(_imports(transport));
      lib.body.add(
        Class((b) {
          b
            ..name = className
            ..modifier = ClassModifier.final$
            ..types.add(TypeReference((t) => t..symbol = 'T'))
            ..implements.add(refer('core.ZfaLink<T>'))
            ..docs.add('/// Layer 3 `$className` transport adapter (ZCG-011).')
            ..constructors.add(_constructor(transport, delegate))
            ..fields.addAll([
              Field(
                (f) => f
                  ..name = '_context'
                  ..modifier = FieldModifier.final$
                  ..type = refer('core.ZfaContext'),
              ),
              Field(
                (f) => f
                  ..name = '_delegate'
                  ..modifier = FieldModifier.final$
                  ..type = refer('core.$delegate<T>'),
              ),
            ])
            ..methods.addAll([
              _patchesGetter(transport),
              _sendMethod(),
              _closeMethod(),
            ]);
        }),
      );
    });
    return '${_header(coreVersion)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  /// The generative constructor: it binds the ambient [ZfaContext] (defaulting
  /// to a fresh root) and the concrete core delegate, forwarding the
  /// [StreamBackpressurePolicy] to that delegate.
  Constructor _constructor(ZfaLinkDescriptor transport, String delegate) =>
      Constructor((c) {
        c
          ..requiredParameters.addAll(_transportParameters(transport))
          ..optionalParameters.addAll([
            Parameter(
              (p) => p
                ..name = 'context'
                ..named = true
                ..type = refer('core.ZfaContext?'),
            ),
            Parameter(
              (p) => p
                ..name = 'backpressure'
                ..named = true
                ..type = refer('core.StreamBackpressurePolicy?'),
            ),
          ])
          ..initializers.addAll([
            Code('_context = context ?? core.ZfaContext.root()'),
            Code('_delegate = ${_delegateCall(transport, delegate)}'),
          ]);
      });

  /// The transport-specific parameters every emitted constructor requires.
  List<Parameter> _transportParameters(ZfaLinkDescriptor transport) => [
    if (transport == ZfaLinkDescriptor.isolate) ...[
      Parameter(
        (p) => p
          ..name = 'outgoing'
          ..type = refer('SendPort'),
      ),
      Parameter(
        (p) => p
          ..name = 'incoming'
          ..type = refer('ReceivePort'),
      ),
    ],
    if (transport == ZfaLinkDescriptor.socket)
      Parameter(
        (p) => p
          ..name = 'socket'
          ..type = refer('Socket'),
      ),
    Parameter(
      (p) => p
        ..name = 'decoder'
        ..type = refer('core.ZfaPatchDecoder<T>'),
    ),
  ];

  /// The `core.<Delegate>` construction the initialiser runs.
  String _delegateCall(ZfaLinkDescriptor transport, String delegate) =>
      switch (transport) {
        ZfaLinkDescriptor.inProcess =>
          'core.$delegate<T>(decoder, backpressure: backpressure)',
        ZfaLinkDescriptor.isolate =>
          'core.$delegate<T>(outgoing: outgoing, incoming: incoming, '
              'decoder: decoder, backpressure: backpressure)',
        ZfaLinkDescriptor.socket =>
          'core.$delegate<T>(socket: socket, decoder: decoder, '
              'backpressure: backpressure)',
      };

  /// The `patches` getter.
  ///
  /// The in-process transport is a local loopback: the delegate's stream is
  /// returned as is. A boundary transport (isolate, socket) forwards frames
  /// that arrive from ANOTHER isolate or process, so the adapter binds that
  /// stream to `_context`: a context already aborted (cancelled, past its
  /// deadline, out of budget) answers an empty stream, and a context aborted
  /// later cancels the delegate subscription and closes the stream instead of
  /// forwarding one more frame (issue #2522). The abort itself stays with
  /// [send], which raises the kernel's typed failure, and with the context a
  /// caller already holds; pause and resume are forwarded so the delegate's
  /// backpressure policy still sees a slow consumer.
  Method _patchesGetter(ZfaLinkDescriptor transport) => Method(
    (m) => m
      ..name = 'patches'
      ..type = MethodType.getter
      ..returns = refer('Stream<ZorphyPatch<T>>')
      ..annotations.add(refer('override'))
      ..body = Code(
        transport == ZfaLinkDescriptor.inProcess
            ? 'return _delegate.patches;'
            : _cancellablePatchesBody,
      ),
  );

  /// The `patches` body a boundary transport emits: bridge the delegate's
  /// single-subscription stream through one controller that also observes
  /// `_context`.
  ///
  /// The cancellation registration is DETACHABLE: `addCancelListener` returns
  /// the detach, [finish] invokes it as soon as the stream is done or
  /// cancelled, and the long-lived token then holds no callback from a
  /// short-lived link (arrrrny/zuraffa#2540 finding 4). [finish] also empties
  /// the mutable [release] slot, so a listener that fires mid-cancel
  /// references no subscription, controller or consumer listener.
  static const String _cancellablePatchesBody =
      'if (_context.abortFailure != null) {\n'
      '  return Stream<ZorphyPatch<T>>.empty();\n'
      '}\n'
      'late final StreamSubscription<ZorphyPatch<T>> subscription;\n'
      'late final StreamController<ZorphyPatch<T>> controller;\n'
      'void Function()? release;\n'
      'void Function()? detachCancelListener;\n'
      'void finish() {\n'
      '  final current = release;\n'
      '  release = null;\n'
      '  current?.call();\n'
      '  final detach = detachCancelListener;\n'
      '  detachCancelListener = null;\n'
      '  detach?.call();\n'
      '}\n'
      'controller = StreamController<ZorphyPatch<T>>(\n'
      '  onListen: () {\n'
      '    release = () {\n'
      '      unawaited(subscription.cancel());\n'
      '      unawaited(controller.close());\n'
      '    };\n'
      '    subscription = _delegate.patches.listen(\n'
      '      (patch) {\n'
      '        if (_context.abortFailure != null) {\n'
      '          finish();\n'
      '          return;\n'
      '        }\n'
      '        controller.add(patch);\n'
      '      },\n'
      '      onError: controller.addError,\n'
      '      onDone: finish,\n'
      '    );\n'
      '    // The kernel exposes no public detachable cancellation registration\n'
      '    // yet (`addCancelListener` is `@internal`); without it a short-lived\n'
      '    // link would leave a callback on the long-lived context token.\n'
      '    // ignore: invalid_use_of_internal_member\n'
      '    detachCancelListener = _context.cancellation.addCancelListener(\n'
      '      finish,\n'
      '    );\n'
      '  },\n'
      '  onPause: () => subscription.pause(),\n'
      '  onResume: () => subscription.resume(),\n'
      '  onCancel: finish,\n'
      ');\n'
      'return controller.stream;';

  /// The `send` method — enforces cancellation/deadline/budget, then forwards.
  Method _sendMethod() => Method(
    (m) => m
      ..name = 'send'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..annotations.add(refer('override'))
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'patch'
            ..type = refer('ZorphyPatch<T>'),
        ),
      )
      ..body = Block.of([
        refer('_context').property('throwIfCancelled').call([]).statement,
        refer('_delegate')
            .property('send')
            .call([refer('patch')])
            .awaited
            .statement,
      ]),
  );

  /// The `close` method — tears the delegate down.
  Method _closeMethod() => Method(
    (m) => m
      ..name = 'close'
      ..returns = refer('Future<void>')
      ..annotations.add(refer('override'))
      ..body = Code('return _delegate.close();'),
  );

  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}

const String _zuraffaCoreUrl = 'package:zuraffa_core/zuraffa_core.dart';
const String _zorphyAnnotationUrl =
    'package:zorphy_annotation/zorphy_annotation.dart';
