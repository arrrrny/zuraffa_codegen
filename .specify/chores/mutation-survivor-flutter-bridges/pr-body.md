## Summary

Pin the `builder` field of the pass-through bridge widget in
`test/self_host/flutter_bridges_test.dart`. The survivor record says the
`fields: [_field('builder', _flutter('WidgetBuilder'))]` mutant was undetected:
the test asserted the constructor and the body but never the field
declaration, so the emitted widget could lose `builder` and still pass.

## Verification

- Shard sweep of `mutation-scope-di-bootstrap.xml` over
  `lib/src/self_host/flutter_bridges.dart`, judged by the paired test:
  0 undetected mutations.

Closes: #1044
