/// The declared-task model the durable DDA plugin reads a
/// `@ZfaDurableTask` declaration into, the readers that turn its scanned
/// decorator arguments into the model's re-emittable shape, the Dart
/// type-syntax helpers it splits type arguments with, and the resolver that
/// maps a referenced wire type to the import that declares it.
library;

import 'dart:convert';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/core/ast/file_parser.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

part 'durable_type_syntax_core.dart';
part 'durable_type_import_resolver.dart';
