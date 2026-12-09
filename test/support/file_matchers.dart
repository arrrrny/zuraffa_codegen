// Copyright (c) 2017, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Matchers for `dart:io` filesystem entities, for tests that assert on an
/// emitted tree.
///
/// A near-verbatim port of `package:file_testing` 3.1.0 — 94 lines across
/// three files upstream — so this package owns its entity matchers instead of
/// depending on them (issue #163). The matcher set, the names and the failure
/// vocabulary are upstream's; the licence text is vendored at
/// `LICENSES/file_testing.txt`.
///
/// **The one adaptation — read this before changing a matcher.** Upstream
/// defines `isFile` / `isDirectory` / `isLink` as bare `TypeMatcher`s that
/// never touch the disk, so upstream's `expect(File(p), isFile)` passes for a
/// path that does not exist. That is the exact opposite of what a test in this
/// repo asserts about an emitted tree: a mistyped golden path must fail, not
/// pass. Here the three entity-kind matchers also require the entity to exist,
/// so `expect(File(p), isFile)` keeps the meaning of the
/// `expect(File(p).existsSync(), isTrue)` it replaces — a regular file, on
/// disk — and a miss fails naming the path. The negatives therefore stay exact
/// too: `expect(File(p), isNot(isFile))`.
///
/// For the kind-agnostic "something is at this path" case, upstream's [exists]
/// is kept as-is.
library;

import 'dart:io';

import 'package:test/test.dart';

/// Matcher that matches an existing [File] — a regular file is on disk at its
/// path.
///
/// Adapted from upstream, which checks the runtime type only; see the library
/// doc. `File(p)` is not a valid expectation for a directory or a missing path.
final Matcher isFile = _ExistingEntity<File>('file');

/// Matcher that matches an existing [Directory].
///
/// Adapted from upstream, which checks the runtime type only; see the library
/// doc.
final Matcher isDirectory = _ExistingEntity<Directory>('directory');

/// Matcher that matches an existing [Link].
///
/// Adapted from upstream, which checks the runtime type only; see the library
/// doc.
final Matcher isLink = _ExistingEntity<Link>('link');

/// Matcher that matches any instance of [FileSystemEntity], existing or not.
///
/// This is upstream's type-only matcher: pair it with [exists] when the
/// presence on disk is what the test is about.
final Matcher isFileSystemEntity = isA<FileSystemEntity>();

/// Matcher that matches any instance of [FileStat].
final Matcher isFileStat = isA<FileStat>();

/// Matcher that matches a [FileSystemEntity] whose `path` matches [path].
///
/// [path] may be a `String`, a predicate, or a [Matcher]. The comparison is
/// exact — the entity's `path` is compared as it is stored, so a caller that
/// spans platforms compares the path it built, not a normalised form.
Matcher hasPath(dynamic path) =>
    isA<FileSystemEntity>().having((entity) => entity.path, 'path', path);

/// Matcher that matches a [FileSystemEntity] that exists on disk, whatever its
/// kind.
final Matcher exists = isA<FileSystemEntity>().having(
  (entity) => entity.existsSync(),
  'existsSync',
  true,
);

/// Matcher that matches a [FileSystemException], optionally narrowed to one
/// whose `osError.errorCode` matches [osErrorCode].
///
/// [osErrorCode] may be an `int`, a predicate, or a [Matcher]. Passing `null`
/// matches any OS error code.
Matcher isFileSystemException([dynamic osErrorCode]) =>
    isA<FileSystemException>().having(
      (exception) => exception.osError?.errorCode,
      'osError.errorCode',
      osErrorCode == null ? anything : wrapMatcher(osErrorCode),
    );

/// Matcher that matches a function or future that throws a
/// [FileSystemException], optionally narrowed to [osErrorCode].
Matcher throwsFileSystemException([dynamic osErrorCode]) =>
    throwsA(isFileSystemException(osErrorCode));

/// Expects [callback] to throw a [FileSystemException] whose
/// `osError.errorCode` matches [osErrorCode].
void expectFileSystemException(dynamic osErrorCode, void Function() callback) {
  expect(callback, throwsFileSystemException(osErrorCode));
}

/// The adapted entity-kind matcher: the value must be a [T] **and** exist.
class _ExistingEntity<T extends FileSystemEntity> extends Matcher {
  _ExistingEntity(this._kind);

  final String _kind;

  @override
  bool matches(dynamic item, Map<dynamic, dynamic> matchState) {
    final dynamic candidate = item;
    return candidate is T && candidate.existsSync();
  }

  @override
  Description describe(Description description) =>
      description.add('an existing $_kind');

  @override
  Description describeMismatch(
    dynamic item,
    Description description,
    Map<dynamic, dynamic> matchState,
    bool verbose,
  ) {
    final dynamic candidate = item;
    if (candidate is! FileSystemEntity) {
      return description.add('is not a $_kind and carries no path: $candidate');
    }
    final where = 'no $_kind exists at \'${candidate.path}\'';
    if (candidate is! T) {
      return description.add('is not a $_kind — $where');
    }
    return description.add('does not exist — $where');
  }
}
