/// Emits the scripted port fake.
///
/// A capability port is an interface, not a data entity: its methods answer
/// `Future<Result<…, AppFailure>>`, so a fake has to replay a cassette of typed
/// outcomes instead of delegating to a store. The emitted fake implements the
/// port exactly, records every call, and routes each outcome through the
/// kernel's `MockScenarioPolicy`; the driver (cassette, call log, scenario
/// driver) is emitted once per run by `MockScriptEmitter`, so the output is
/// self-contained.
///
/// Emission is 100% `package:code_builder` (AGENTS.md rule 2) and a pure
/// function of the [PortSpec]: declaration order in, byte-identical text out
/// (AGENTS.md rule 3).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

import 'port_spec.dart';
part 'port_fake_emitter_part.dart';

/// Emits `Fake<Port>` for one [PortSpec].
