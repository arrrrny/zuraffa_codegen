/// The routing half of the emitted navigation test suite (issue #769): the
/// tab shell and the stack transitions above it.
library;

import 'flutter_navigation_test_routing_support.dart';
import 'flutter_navigation_test_stack.dart';
import 'flutter_navigation_test_tab_shell.dart';

/// The tab-shell and stack-routing tests, appended to the root suite.
const String navigationTestRoutingBody =
    '$navigationTestTabShellBody$navigationTestStackBody$navigationTestRoutingSupportBody';
