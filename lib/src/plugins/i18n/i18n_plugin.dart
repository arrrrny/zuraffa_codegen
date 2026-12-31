/// The `i18n` plugin: emits the typed internationalization surface (ZCG-010 /
/// issue #67).
///
/// Two colocated files are planned for one [I18nSpec]:
///
///  * `strings.dart` — an `abstract interface class Strings` with one typed
///    getter per message key. A plain message is a `String get`; a plural
///    message is a `String method(int count)`; a gender message is a
///    `String method(String gender)`. A consumer references `strings.greeting`
///    instead of a stringly-typed `'greeting'` lookup.
///  * `app_strings.dart` — a `final class <App>Strings implements Strings`
///    holding a reactive `ZfaSignal<String> activeLocale` (seeded with the
///    default locale), a `locale` convenience getter and a `setLocale` writer,
///    and the ICU `Intl.plural(...)` / `Intl.gender(...)` bodies the interface
///    declares.
///
/// The plugin also contributes the identical-keys `verify` gate: every locale
/// file under `assets/i18n/` must declare the same key set as the default
/// locale, or the run is red with one reason per offending locale.
///
/// Emission is 100% `package:code_builder` and deterministic.
library;

import 'dart:convert';

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/i18n_patterns.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/context/file_system.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_context.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/plugin_system/plugin_lifecycle.dart';
import '../../core/transaction/file_operation.dart';
part 'i18n_plugin_part.dart';

/// Emits the typed strings interface and its reactive implementation for one
/// [I18nSpec], and verifies every locale declares the same keys.
