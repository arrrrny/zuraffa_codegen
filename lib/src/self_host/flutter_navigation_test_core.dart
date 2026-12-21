/// The pattern/parser/buffer and delegate-core half of the emitted
/// navigation test suite (issue #769).
library;

import 'flutter_navigation_test_delegate.dart';
import 'flutter_navigation_test_delegate_guards.dart';
import 'flutter_navigation_test_delegate_lifecycle.dart';
import 'flutter_navigation_test_parser.dart';
import 'flutter_navigation_test_pattern.dart';

/// The pattern, parser, buffer and delegate-core tests, prepended to the
/// routing half by the root suite.
const String navigationTestCoreBody =
    '$navigationTestPatternBody$navigationTestParserBody'
    '$navigationTestDelegateBody$navigationTestDelegateGuardBody'
    '$navigationTestDelegateLifecycleBody';
