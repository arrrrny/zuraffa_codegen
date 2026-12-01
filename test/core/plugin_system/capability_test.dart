import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';

void main() {
  test('a capability is its name', () {
    expect(const Capability('entity').name, 'entity');
  });

  test('equal names are equal capabilities and hash alike', () {
    expect(const Capability('di'), const Capability('di'));
    expect({const Capability('di')}.contains(const Capability('di')), isTrue);
  });

  test('different names are different capabilities', () {
    expect(const Capability('di'), isNot(const Capability('state')));
  });

  test('the named capabilities carry their documented names', () {
    expect(Capability.entity.name, 'entity');
    expect(Capability.usecase.name, 'usecase');
    expect(Capability.repository.name, 'repository');
    expect(Capability.di.name, 'di');
    expect(Capability.state.name, 'state');
    expect(Capability.ui.name, 'ui');
  });

  test('the named capabilities are distinct', () {
    expect({
      Capability.entity,
      Capability.usecase,
      Capability.repository,
      Capability.di,
      Capability.state,
      Capability.ui,
    }, hasLength(6));
  });
}
