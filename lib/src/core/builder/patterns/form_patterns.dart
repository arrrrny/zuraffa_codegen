/// The reactive-form descriptor the form emitter builds from (ZCG-006 /
/// ZCG-010 / issue #64).
///
/// A [FormSpec] is the generator-facing shape of a reactive form: the entity
/// whose `<Entity>Fields` constants and `ZorphyLens<T, V>` accessors key the
/// slice, plus the debounce window the slice waits before a debounced async
/// validation runs. The plugin is a pure function of this value, so the form's
/// configuration lives in exactly one place.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'form_patterns.zorphy.dart';

/// One reactive form's configuration.
@ZorphyValue()
final class $FormSpec {
  /// Creates a form spec over [entity] with the given [debounce] window.
  const $FormSpec({
    required this.entity,
    this.debounce = const Duration(milliseconds: 300),
  });

  /// The clean entity type name the form edits, e.g. `'Product'`.
  ///
  /// The emitted `ZfaFormSlice<T>` is generic over this entity; the name is
  /// carried so the generated doc names the `<Entity>Fields` constants and the
  /// `ZorphyLens<T, V>` accessors that key the slice's per-field signals.
  final String entity;

  /// The debounce window a debounced async validation waits before it runs.
  ///
  /// A keystroke resets the timer, so only the last edit within [debounce]
  /// triggers the validator — the fifth of the form slice's tracked states.
  final Duration debounce;
}
