/// The adapter read and stream emitters: `query`, `_snapshot`, `watch`,
/// `watchQuery`, `_notify`, `load`, `decode` and `_decodeAll`, plus the
/// `_persist` entrypoint the mutators order (split out of `PersistenceFactory`).
///
/// The `_persist` body — including its store-key preflight — lives beside the
/// serialized chain that calls it, in
/// `persistence_adapter_mutation_emitters.dart`; `dispose` and its
/// chain-release block live beside the adapter class in
/// `persistence_adapter_emitters.dart`.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';

part 'persistence_adapter_stream_emitters_read.dart';
part 'persistence_adapter_stream_emitters_load.dart';
