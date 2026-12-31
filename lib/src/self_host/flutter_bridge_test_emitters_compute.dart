/// The `ZfaComputeBuilder` mount-test template, moved out of
/// `flutter_bridge_test_emitters.dart` to satisfy the 500-line module ceiling
/// (the zero-budget baseline forbids recording it instead). Emitted output is
/// byte-identical to the previous single-file form.
part of 'flutter_bridges.dart';

/// The `ZfaComputeBuilder` mount suites: rerun on input change, on a work
/// closure change, and never on identical work.
const String _computeBuilderSmokeTest = '''
testWidgets('ZfaComputeBuilder reruns when its input changes', (tester) async {
  Widget app(int input, int Function(int) work) => Directionality(
    textDirection: TextDirection.ltr,
    child: ZfaComputeBuilder<int, int>(
      pool: const InlineComputePool(),
      input: input,
      work: work,
      builder: (context, snapshot) =>
          Text('\${snapshot.data?.valueOrNull ?? 'pending'}'),
    ),
  );
  int work(int value) => value * 2;
  await tester.pumpWidget(app(1, work));
  await tester.pumpAndSettle();
  expect(find.text('2'), findsOneWidget);
  await tester.pumpWidget(app(2, work));
  await tester.pumpAndSettle();
  expect(find.text('4'), findsOneWidget);
});

testWidgets('ZfaComputeBuilder reruns when its work closure changes', (
  tester,
) async {
  Widget app(int Function(int) work) => Directionality(
    textDirection: TextDirection.ltr,
    child: ZfaComputeBuilder<int, int>(
      pool: const InlineComputePool(),
      input: 1,
      work: work,
      builder: (context, snapshot) =>
          Text('\${snapshot.data?.valueOrNull ?? 'pending'}'),
    ),
  );
  await tester.pumpWidget(app((value) => value * 2));
  await tester.pumpAndSettle();
  expect(find.text('2'), findsOneWidget);
  await tester.pumpWidget(app((value) => value * 3));
  await tester.pumpAndSettle();
  expect(find.text('3'), findsOneWidget);
});

testWidgets('ZfaComputeBuilder does not rerun identical work', (tester) async {
  var runs = 0;
  int work(int value) {
    runs++;
    return value * 2;
  }
  Widget app() => Directionality(
    textDirection: TextDirection.ltr,
    child: ZfaComputeBuilder<int, int>(
      pool: const InlineComputePool(),
      input: 1,
      work: work,
      builder: (context, snapshot) =>
          Text('\${snapshot.data?.valueOrNull ?? 'pending'}'),
    ),
  );
  await tester.pumpWidget(app());
  await tester.pumpAndSettle();
  expect(runs, 1);
  await tester.pumpWidget(app());
  await tester.pumpAndSettle();
  expect(runs, 1);
});
''';
