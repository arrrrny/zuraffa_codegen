part of 'flutter_bridges.dart';

/// `ZfaWindowScope`: the multi-window / multi-profile sharing scope.
///
/// Binds no kernel type of its own (issue #740): it is the concrete named
/// scope a desktop host mounts once per window, carrying the window id, the
/// optional profile id and the `ZfaContainer` that every window of the same
/// profile shares. `ZfaScope` stays the generic typed scope; this is the
/// desktop identity on top of it.
Library _windowScope() {
  const widget = 'ZfaWindowScope';

  return _library(
    [_flutterImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('InheritedWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// The identity of one desktop window: its [windowId], the optional',
          '/// [profileId] it belongs to, and the [container] shared by every',
          '/// window of that profile.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('windowId'),
              _namedToThis('container'),
              _namedToThis('profileId', required: false),
              _superNamed('child'),
            ]);
          }),
        ],
        fields: [
          _field('windowId', refer('String')),
          _field('profileId', _nullable(refer('String'))),
          _field('container', _zfa('ZfaContainer')),
        ],
        methods: [
          _method(
            'of',
            static: true,
            returns: _type(widget),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final scope =
    context.dependOnInheritedWidgetOfExactType<$widget>();
if (scope == null) {
  throw FlutterError(
    '$widget.of called outside a $widget subtree',
  );
}
return scope;
'''),
          ),
          _method(
            'maybeOf',
            static: true,
            returns: _nullable(_type(widget)),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code(
              'return context.dependOnInheritedWidgetOfExactType<$widget>();',
            ),
          ),
          _method(
            'updateShouldNotify',
            override: true,
            returns: refer('bool'),
            required: [_param('oldWidget', _type(widget))],
            body: Code(
              '\nreturn oldWidget.windowId != windowId ||\n    oldWidget.profileId != profileId ||\n    !identical(oldWidget.container, container);\n',
            ),
          ),
        ],
      ),
    ],
  );
}
