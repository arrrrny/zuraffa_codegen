import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_template_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/intent_field_audit.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_spec.dart';

UseCaseSpec _spec({
  String intentType = 'ApplyPromoIntent',
  List<DurablePhase> phases = const <DurablePhase>[],
  bool durable = false,
  List<String> identityFields = const <String>[],
}) => UseCaseSpec(
  name: 'ApplyPromo',
  outputType: 'PromotionRule',
  intentType: intentType,
  kind: UseCaseKind.use,
  dependencies: const ['PromotionRuleRepository'],
  phases: phases,
  durable: durable,
  identityFields: identityFields,
);

DurablePhase _phase(List<PhaseArgument>? arguments) => DurablePhase(
  name: 'apply',
  inputType: 'ApplyPromoIntent',
  outputType: 'PromotionRule',
  serviceField: '_promotionRuleRepository',
  executeMethod: 'getById',
  arguments: arguments,
);

void main() {
  group('IntentFieldAudit.usageOf', () {
    test('names every field an explicit argument reads', () {
      final usage = IntentFieldAudit.usageOf(
        _spec(
          phases: [
            _phase(const [
              PhaseArgument('intent.cartId'),
              PhaseArgument('intent.promoCode'),
            ]),
          ],
        ),
      );
      expect(usage.wholeIntent, isFalse);
      expect(usage.named, {'cartId', 'promoCode'});
    });

    test('a bare intent reference reads the whole intent', () {
      final usage = IntentFieldAudit.usageOf(
        _spec(
          phases: [
            _phase(const [PhaseArgument('intent')]),
          ],
        ),
      );
      expect(usage.wholeIntent, isTrue);
    });

    test('an inferred first-phase argument reads the whole intent', () {
      final usage = IntentFieldAudit.usageOf(_spec(phases: [_phase(null)]));
      expect(usage.wholeIntent, isTrue);
    });

    test(
      'a first-phase stepInput reads the intent in an ephemeral use case',
      () {
        // zuraffa_codegen#1343: the wired body rewrites stepInput to intent in
        // the first phase, so those reads consume the same intent fields.
        final usage = IntentFieldAudit.usageOf(
          _spec(
            phases: [
              _phase(const [PhaseArgument('stepInput.promoCode')]),
            ],
          ),
        );
        expect(usage.wholeIntent, isFalse);
        expect(usage.named, {'promoCode'});
      },
    );

    test('a bare first-phase stepInput reads the whole intent', () {
      final usage = IntentFieldAudit.usageOf(
        _spec(
          phases: [
            _phase(const [PhaseArgument('stepInput')]),
          ],
        ),
      );
      expect(usage.wholeIntent, isTrue);
    });

    test('a durable identity field is consumed by extractIdentity', () {
      final usage = IntentFieldAudit.usageOf(
        _spec(
          durable: true,
          identityFields: const ['orderId'],
          phases: [
            _phase(const [PhaseArgument('stepInput.idempotencyKey')]),
          ],
        ),
      );
      expect(usage.wholeIntent, isFalse);
      expect(usage.named, {'orderId', 'idempotencyKey'});
    });

    test('the streaming template reads the whole intent', () {
      final usage = IntentFieldAudit.usageOf(
        UseCaseSpec(
          name: 'CompareOffers',
          outputType: 'Offer',
          intentType: 'CompareOffersIntent',
          kind: UseCaseKind.watch,
          dependencies: const ['OfferPort'],
          streaming: const UseCaseStreamingSpec(
            serviceField: '_offerPort',
            sourceMethod: 'offers',
            itemMethod: 'rank',
          ),
        ),
      );
      expect(usage.wholeIntent, isTrue);
    });

    test('the store-freshness template reads the whole intent', () {
      final usage = IntentFieldAudit.usageOf(
        UseCaseSpec(
          name: 'HydratePrice',
          outputType: 'Price',
          intentType: 'HydratePriceIntent',
          kind: UseCaseKind.use,
          dependencies: const ['PricePort'],
          storeFreshness: const UseCaseStoreFreshnessSpec(
            serviceField: '_pricePort',
            portMethod: 'fetch',
            keyExpression: 'intent.listingId',
            freshnessWindow: Duration(minutes: 5),
          ),
        ),
      );
      expect(usage.wholeIntent, isTrue);
    });

    test('a method call on intent consumes no field', () {
      // `intent.copyWith(...)` / `intent.toWire()` read a member, not a
      // payload field: the reference never marks the whole intent, and a
      // method name can never collide with a field name in one class.
      final usage = IntentFieldAudit.usageOf(
        _spec(
          phases: [
            _phase(const [PhaseArgument('intent.toWire()')]),
          ],
        ),
      );
      expect(usage.named, isNot(contains('cartId')));
      expect(usage.wholeIntent, isFalse);
    });
  });

  group('IntentFieldAudit.problemsFor', () {
    late Directory consumer;

    setUp(() {
      consumer = Directory.systemTemp.createTempSync('zfa_intent_audit_');
      File(p.join(consumer.path, 'pubspec.yaml'))
        ..createSync(recursive: true)
        ..writeAsStringSync('name: shop_app\n');
      File(p.join(consumer.path, '.dart_tool', 'package_config.json'))
        ..createSync(recursive: true)
        ..writeAsStringSync(
          const JsonEncoder.withIndent('  ').convert({
            'configVersion': 2,
            'packages': [
              {
                'name': 'shop_app',
                'rootUri': '../',
                'packageUri': 'lib/',
                'languageVersion': '3.9',
              },
            ],
          }),
        );
    });

    tearDown(() => consumer.deleteSync(recursive: true));

    void writeIntent(String source, {String? part}) {
      final library = File(
        p.join(consumer.path, 'lib/src/domain/intents/apply_promo_intent.dart'),
      )..createSync(recursive: true);
      library.writeAsStringSync(source);
      if (part != null) {
        File(p.join(consumer.path, 'lib/src/domain/intents/promo.zorphy.dart'))
            .writeAsStringSync(part);
      }
    }

    const intentUri =
        'package:shop_app/src/domain/intents/apply_promo_intent.dart';
    const imports = {'ApplyPromoIntent': intentUri};

    List<String> problems(UseCaseSpec spec) => IntentFieldAudit.problemsFor(
      spec,
      typeImports: imports,
      projectRoot: consumer.path,
    );

    test('flags a declared field no phase reads', () {
      writeIntent(
        'class ApplyPromoIntent {\n'
        '  ApplyPromoIntent({required this.cartId, required this.promoCode});\n'
        '  final String cartId;\n'
        '  final String promoCode;\n'
        '}\n',
      );
      final found = problems(
        _spec(
          phases: [
            _phase(const [PhaseArgument('intent.promoCode')]),
          ],
        ),
      );
      expect(found, hasLength(1));
      expect(found.single, contains('cartId'));
      expect(found.single, isNot(contains('promoCode')));
    });

    test('accepts an intent whose every field is read', () {
      writeIntent(
        'class ApplyPromoIntent {\n'
        '  ApplyPromoIntent({required this.cartId, required this.promoCode});\n'
        '  final String cartId;\n'
        '  final String promoCode;\n'
        '}\n',
      );
      expect(
        problems(
          _spec(
            phases: [
              _phase(const [
                PhaseArgument('intent.cartId'),
                PhaseArgument('intent.promoCode'),
              ]),
            ],
          ),
        ),
        isEmpty,
      );
    });

    test('reads fields declared in a part file', () {
      writeIntent(
        "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
        "part 'promo.zorphy.dart';\n"
        '@ZorphyIntent()\n'
        'abstract class \$ApplyPromoIntent {\n'
        '  String get cartId;\n'
        '  String get promoCode;\n'
        '}\n',
        part:
            "part of 'apply_promo_intent.dart';\n"
            'class ApplyPromoIntent implements \$ApplyPromoIntent {\n'
            '  ApplyPromoIntent({required this.cartId, required this.promoCode});\n'
            '  @override\n'
            '  final String cartId;\n'
            '  @override\n'
            '  final String promoCode;\n'
            '  @override\n'
            '  String get intentName => r\'applyPromo\';\n'
            '  @override\n'
            '  bool get replaySafe => false;\n'
            '}\n',
      );
      final found = problems(
        _spec(
          phases: [
            _phase(const [PhaseArgument('intent.cartId')]),
          ],
        ),
      );
      // `intentName` / `replaySafe` are framework getters, not payload.
      expect(found.single, contains('promoCode'));
      expect(found.single, isNot(contains('intentName')));
      expect(found.single, isNot(contains('replaySafe')));
    });

    test('follows a union intent into its variants', () {
      // A union intent's variants declare their own payload fields; a mapping
      // that drops one must be caught, so the audit follows the hierarchy.
      writeIntent(
        "part 'promo.zorphy.dart';\n"
        'abstract class \$ApplyPromoIntent {\n'
        '  String get cartId;\n'
        '}\n',
        part:
            "part of 'apply_promo_intent.dart';\n"
            'sealed class ApplyPromoIntent implements \$ApplyPromoIntent {\n'
            '  ApplyPromoIntent({required this.cartId});\n'
            '  final String cartId;\n'
            '}\n'
            'class PromoStarted implements ApplyPromoIntent {\n'
            '  PromoStarted({required this.cartId, required this.promoCode});\n'
            '  final String cartId;\n'
            '  final String promoCode;\n'
            '}\n',
      );
      final found = problems(
        _spec(
          phases: [
            _phase(const [PhaseArgument('intent.cartId')]),
          ],
        ),
      );
      expect(found, hasLength(1));
      expect(found.single, contains('promoCode'));
      expect(found.single, isNot(contains('cartId')));
    });

    test('skips the signposted stub, which has no mapping yet', () {
      writeIntent(
        'class ApplyPromoIntent {\n'
        '  final String cartId;\n'
        '}\n',
      );
      expect(problems(_spec()), isEmpty);
    });

    test('skips a type that does not resolve from the package', () {
      expect(
        problems(_spec(intentType: 'UnknownIntent', phases: [_phase(null)])),
        isEmpty,
      );
    });

    test('skips a body extension the consumer owns', () {
      writeIntent(
        'class ApplyPromoIntent {\n'
        '  final String cartId;\n'
        '}\n',
      );
      final base = _spec(
        phases: [
          _phase(const [PhaseArgument('intent.cartId')]),
        ],
      );
      // Same fields, but the body lives in the consumer's part.
      final extension = UseCaseSpec(
        name: base.name,
        outputType: base.outputType,
        intentType: base.intentType,
        kind: base.kind,
        dependencies: base.dependencies,
        phases: base.phases,
        bodyExtension: true,
      );
      expect(problems(extension), isEmpty);
    });

    test('a scope token inside a string literal is not a read', () {
      // The literal mentions intent.cartId, but no phase reads cartId for
      // real; the audit must ignore the literal and still flag it (#2303).
      writeIntent(
        'class ApplyPromoIntent {\n'
        '  ApplyPromoIntent({required this.cartId, required this.promoCode});\n'
        '  final String cartId;\n'
        '  final String promoCode;\n'
        '}\n',
      );
      final found = problems(
        _spec(
          phases: [
            _phase(const [
              PhaseArgument('"intent.cartId is stale" + intent.promoCode'),
            ]),
          ],
        ),
      );
      expect(found, hasLength(1));
      expect(found.single, contains('cartId'));
      expect(found.single, isNot(contains('promoCode')));
    });

    test('a scope token inside a comment is not a read', () {
      writeIntent(
        'class ApplyPromoIntent {\n'
        '  ApplyPromoIntent({required this.cartId, required this.promoCode});\n'
        '  final String cartId;\n'
        '  final String promoCode;\n'
        '}\n',
      );
      final found = problems(
        _spec(
          phases: [
            _phase(const [
              PhaseArgument('intent.promoCode // intent.cartId is stale'),
            ]),
          ],
        ),
      );
      expect(found, hasLength(1));
      expect(found.single, contains('cartId'));
      expect(found.single, isNot(contains('promoCode')));
    });

    test('a bare scope word inside a string does not mark the whole intent', () {
      writeIntent(
        'class ApplyPromoIntent {\n'
        '  ApplyPromoIntent({required this.cartId, required this.promoCode});\n'
        '  final String cartId;\n'
        '  final String promoCode;\n'
        '}\n',
      );
      final found = problems(
        _spec(
          phases: [
            _phase(const [
              PhaseArgument('"mention intent here" + intent.promoCode'),
            ]),
          ],
        ),
      );
      expect(found, hasLength(1));
      expect(found.single, contains('cartId'));
    });

    test('does not flag framework getters or private members as unread', () {
      writeIntent(
        'class ApplyPromoIntent {\n'
        '  ApplyPromoIntent({required this.cartId});\n'
        '  final String cartId;\n'
        '  String get copyWith => this;\n'
        '  String get principalKey => cartId;\n'
        '  int _internalCounter = 0;\n'
        '}\n',
      );
      final found = problems(
        _spec(
          phases: [
            _phase(const [PhaseArgument('intent.cartId')]),
          ],
        ),
      );
      expect(found, isEmpty);
    });
  });
}
