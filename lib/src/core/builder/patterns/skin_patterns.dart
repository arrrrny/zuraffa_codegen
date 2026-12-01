/// The accessibility-bearing UI vocabulary the skin emitters build from
/// (ZCG-010 / issue #66).
///
/// A [UiNode] is the generator-facing shape of one widget in a feature's view
/// tree: the widget kind, the children it wraps, and the three semantics
/// fields the issue names — `semanticsLabel`, `semanticsRole` and
/// `excludeFromSemantics`. Accessibility is *emitted, not optional*: whether a
/// node must carry a label is derived from its [UiNodeKind], so a caller cannot
/// forget a flag and silently drop the requirement.
library;

/// One widget kind a [UiNode] can describe.
///
/// The interactive kinds are exactly the three the issue's acceptance criterion
/// names; [isInteractive] is the single source of truth the ZFA008 audit reads.
enum UiNodeKind {
  /// A labelled push button.
  button,

  /// A button whose content is an icon, so it has no visible text to read.
  iconButton,

  /// A text input the user types into.
  textField,

  /// A static run of text.
  text,

  /// A static image.
  image,

  /// A layout wrapper with no semantics of its own.
  container;

  /// Whether a node of this kind is interactive, and therefore a11y-bearing.
  bool get isInteractive => switch (this) {
    button || iconButton || textField => true,
    text || image || container => false,
  };

  /// Every interactive kind, in declaration order.
  static const Set<UiNodeKind> interactiveKinds = {
    button,
    iconButton,
    textField,
  };
}

/// The semantic role a [UiNode] exposes to the platform a11y tree.
///
/// [wireName] is the stable token the emitted `semanticsRole:` argument
/// carries, so a role is never emitted as a bare Dart enum instance.
enum UiSemanticsRole {
  /// A tappable control that performs an action.
  button('button'),

  /// A tappable control that navigates.
  link('link'),

  /// An editable text field.
  textField('textField'),

  /// A static image.
  image('image'),

  /// A checkable control.
  checkbox('checkbox'),

  /// A heading that structures the screen.
  heading('heading'),

  /// No role: the node is presentational.
  none('none');

  /// Creates a role with its wire [wireName].
  const UiSemanticsRole(this.wireName);

  /// The stable token this role is emitted as.
  final String wireName;
}

/// One widget in a feature's view tree, with its accessibility semantics.
class UiNode {
  /// Creates a node over [name] and [kind].
  ///
  /// Every semantics field defaults to the absent value, so a node that omits
  /// them is visibly unlabelled rather than silently carrying a placeholder.
  const UiNode({
    required this.name,
    required this.kind,
    this.semanticsLabel,
    this.semanticsRole,
    this.excludeFromSemantics = false,
    this.children = const [],
  });

  /// The widget's source name, e.g. `'submit'`.
  final String name;

  /// What kind of widget this node is.
  final UiNodeKind kind;

  /// The label a screen reader announces, or null when none was declared.
  final String? semanticsLabel;

  /// The role exposed to the a11y tree, or null when none was declared.
  final UiSemanticsRole? semanticsRole;

  /// Whether the node is dropped from the a11y tree entirely.
  final bool excludeFromSemantics;

  /// The nodes this one wraps, in declaration order.
  final List<UiNode> children;

  /// Whether this node is interactive, and therefore a11y-bearing.
  bool get isInteractive => kind.isInteractive;

  /// Whether this node must carry a [semanticsLabel] to pass ZFA008.
  ///
  /// A node needs a label exactly when it is interactive and kept in the a11y
  /// tree: an excluded node is out of the tree by construction, and a
  /// presentational node has nothing to announce. A blank label is missing, not
  /// a label.
  bool get needsSemanticsLabel =>
      isInteractive &&
      !excludeFromSemantics &&
      (semanticsLabel?.trim().isEmpty ?? true);
}
