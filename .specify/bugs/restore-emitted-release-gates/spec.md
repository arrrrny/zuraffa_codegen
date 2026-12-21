# Specification: restore emitted release gates

## Acceptance criteria

- **AC-1:** The real emitted Flutter navigation test suite passes `flutter analyze --fatal-infos` under the consumer lint options. Simple identifier interpolations such as `${index}` are emitted as `$index`; expressions that require braces, including `${index + 1}` and property accesses, retain their required syntax.
- **AC-2:** Every hand-written source outside the approved module-size baseline is at most 500 lines. The use-case plugin, federated audit, Flutter bridge test emitters, and navigation delegate test fragments are decomposed along existing responsibility boundaries without changing their public behavior.
- **AC-3:** No emitted Layer 3 source throws `StateError` or `UnsupportedError`. An incomplete store-adapter drain throws retryable `AppFailure.storage`, preserves reverse-order draining and failed-adapter requeueing, resets the overlap guard before throwing, and leaves the scope retryable.
- **AC-4:** The complete `dart test -j 2` suite passes on the clean fixed tree, with format and fatal-infos analysis clean and generated outputs reproduced through their emitters.

## Reproduction scenario

On clean master `6e3fed2d91cfe335b74e75e022c20e1ae66b68c5`, run the focused gates in `test/self_host/flutter_bridges_compiles_clean_test.dart`, `test/release/module_size_ceiling_test.dart`, and `test/release/emitted_layer3_contract_test.dart`. They fail for the emitted lint infos, four oversized modules, and the raw disposal exception respectively.

## Non-goals

- Do not suppress analyzer findings, raise the module-size budget, add baseline exemptions, or weaken the raw-throw contract.
- Do not hand-edit generated parts or facade output.
- Do not change unrelated generator behavior or public APIs.
