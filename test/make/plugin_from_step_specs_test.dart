import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_template_specs.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

/// Pairing test for the spec defaults (AGENTS.md rule 11): what a bare step
/// fills in and what it synthesizes from the target.
void main() {
  test('an entity step defaults to a String scalar principal key', () {
    expect(defaultSpecFor(MakeStep(plugin: 'entity', target: 'Product')), {
      'principalKey': 'id',
      'fields': {'id': 'String'},
    });
  });

  test('a browser-rpc step defaults to one read-only ping method', () {
    final spec = defaultSpecFor(
      MakeStep(plugin: 'browser_rpc', target: 'BrowserRpc'),
    );
    expect(spec['capability'], 'Example');
    expect(spec['version'], '1.0.0');
    expect(
      (spec['methods']! as List<Object?>).single,
      containsPair('name', 'ping'),
    );
  });

  test('a usecase step synthesizes a run phase from the target', () {
    expect(synthesizedSpecFor(MakeStep(plugin: 'usecase', target: 'Product')), {
      'outputType': 'Product',
      'identityFields': ['id'],
      'phases': [
        {
          'name': 'run',
          'inputType': 'ProductIntent',
          'outputType': 'Product',
          'serviceField': '_service',
          'executeMethod': 'run',
        },
      ],
    });
  });

  test('a plugin with no defaults stays empty', () {
    expect(
      defaultSpecFor(MakeStep(plugin: 'repository', target: 'Product')),
      {<String, Object?>{}}.single,
    );
  });

  test('a streaming template parses its pool options', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'usecase',
        target: 'CompareOffers',
        spec: const {
          'kind': 'watch',
          'intentType': 'CompareOffersIntent',
          'outputType': 'OfferComparison',
          'dependencies': ['OfferService'],
          'streaming': {
            'sourceMethod': 'watchOffers',
            'itemMethod': 'compare',
            'poolSize': 3,
            'capacity': 8,
            'perItemTimeoutMs': 2000,
            'backpressure': 'buffer',
          },
        },
      ),
    ) as UseCasePlugin;

    final streaming = plugin.usecases.single.streaming!;
    expect(streaming.serviceField, '_offerService');
    expect(streaming.poolSize, 3);
    expect(streaming.capacity, 8);
    expect(streaming.perItemTimeoutMs, 2000);
    expect(streaming.backpressure, UseCaseBackpressure.dropLatest);
  });

  test('a store-freshness template parses its window and key', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'usecase',
        target: 'HydratePrice',
        spec: const {
          'kind': 'use',
          'intentType': 'HydratePriceIntent',
          'outputType': 'Price',
          'dependencies': ['PricePort'],
          'storeFreshness': {
            'portMethod': 'fetch',
            'keyExpression': 'intent.listingId',
            'freshnessWindow': '5m',
          },
        },
      ),
    ) as UseCasePlugin;

    final freshness = plugin.usecases.single.storeFreshness!;
    expect(freshness.serviceField, '_pricePort');
    expect(freshness.freshnessWindow, const Duration(minutes: 5));
    expect(freshness.freshField, 'updatedAt');
    expect(freshness.storeType, isNull);
  });

  test('a durable guard parses its replay policy', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'usecase',
        target: 'VerifyReceipt',
        spec: const {
          'intentType': 'VerifyReceiptIntent',
          'outputType': 'Receipt',
          'identityFields': ['receiptId'],
          'dependencies': ['ReceiptService'],
          'phases': [
            {
              'name': 'verify',
              'inputType': 'VerifyReceiptIntent',
              'outputType': 'Receipt',
              'serviceField': '_receiptService',
              'executeMethod': 'verify',
            },
          ],
          'durableGuard': {
            'replayPolicy': 'safe',
            'commitOnTerminalFailure': false,
          },
        },
      ),
    ) as UseCasePlugin;

    final guard = plugin.usecases.single.durableGuard!;
    expect(guard.replayPolicy, UseCaseReplayPolicy.safe);
    expect(guard.journalFirst, isTrue);
    expect(guard.commitOnTerminalFailure, isFalse);
  });

  test('an unknown streaming key is a usage error', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'CompareOffers',
          spec: const {
            'kind': 'watch',
            'streaming': {'bogus': 1},
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });
}
