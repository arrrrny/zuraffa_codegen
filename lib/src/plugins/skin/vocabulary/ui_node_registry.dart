/// The skin vocabulary authority: the in-memory index of v8 `UiNode` contracts
/// (ZCG-010 / issue #44).
///
/// A skin resolves a node by its stable `contractId` (e.g. `zfa.button`). The
/// registry is the single source of truth the [VocabularySchemaExporter] and
/// [UiPayloadValidator] read; it rejects a duplicate id so a contract can never
/// be shadowed by a second declaration.
///
/// This is a pure-Dart authority: it names no Flutter or `nocterm` symbol. The
/// v8 polymorphic `UiNode` AST lives in `zuraffa_ui`; here a node is reduced to
/// the generator-facing [UiNodeContract] value the emitters build specs from
/// (AGENTS.md rule 1 — the input contract is a plain descriptor, not a kernel
/// type re-declared).
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'ui_node_registry.zorphy.dart';

/// One node contract the vocabulary authority indexes.
@ZorphyValue()
class $UiNodeContract {
  /// Creates a contract for [contractId] of [kind] with optional [bindings].
  const $UiNodeContract({
    required this.contractId,
    required this.kind,
    this.bindings = const [],
    this.visibleWhen,
  });

  /// The stable contract element id, e.g. `'zfa.button'`.
  final String contractId;

  /// The node kind discriminator, e.g. `'button'`.
  final String kind;

  /// The binding URIs this node accepts, e.g. `'store:user.name'`.
  final List<String> bindings;

  /// The default visibility expression, when the node is conditionally shown.
  final String? visibleWhen;
}

/// The authority over a set of [UiNodeContract]s, indexed by `contractId`.
class UiNodeRegistry {
  /// Creates a registry over [nodes], rejecting a duplicate `contractId`.
  UiNodeRegistry({List<UiNodeContract> nodes = const []}) {
    for (final node in nodes) {
      _add(node);
    }
  }

  final Map<String, UiNodeContract> _byId = <String, UiNodeContract>{};

  /// Every indexed `contractId`, in insertion order.
  List<String> get contractIds => _byId.keys.toList(growable: false);

  /// Every indexed contract, in insertion order.
  List<UiNodeContract> get nodes => _byId.values.toList(growable: false);

  /// The registered `contractId`s as a set — the lookup the ZFA_A11Y_LABEL audit
  /// consults to decide whether a custom widget is known (issue #70). The set
  /// carries no ordering contract; the audit only tests membership.
  Set<String> get registeredContractIds => _byId.keys.toSet();

  /// Registers [node], rejecting a duplicate `contractId`.
  ///
  /// This is the registration hook a `@ZfaWidgetComponent(contractId: ...)`
  /// custom widget lands through: a skin registers the contract once, and every
  /// [UiNode] of [UiNodeKind.custom] that names it then passes ZFA_A11Y_LABEL.
  void register(UiNodeContract node) => _add(node);

  void _add(UiNodeContract node) {
    if (_byId.containsKey(node.contractId)) {
      throw ArgumentError('duplicate contractId: ${node.contractId}');
    }
    _byId[node.contractId] = node;
  }

  /// Resolves the contract for [contractId], or `null` when unknown.
  UiNodeContract? resolve(String contractId) => _byId[contractId];

  /// Whether [contractId] is a known contract.
  bool knows(String contractId) => _byId.containsKey(contractId);
}
