import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_template_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_spec.dart';

void main() {
  group('UseCaseSpec name and path resolution', () {
    test('both spellings of one use case resolve one class, task and file', () {
      final bare = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: ['ListingRepository'],
      );
      final suffixed = const UseCaseSpec(
        name: 'FetchListingUseCase',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: ['ListingRepository'],
      );
      expect(bare.resolvedClassName, 'FetchListingUseCase');
      expect(suffixed.resolvedClassName, 'FetchListingUseCase');
      // The task name strips only the suffix; the file stem snake-cases it.
      expect(bare.resolvedTaskName, 'FetchListing');
      expect(suffixed.resolvedTaskName, bare.resolvedTaskName);
      expect(
        bare.resolvedOutputPath,
        'lib/src/domain/usecases/fetch_listing.dart',
      );
      expect(suffixed.resolvedOutputPath, bare.resolvedOutputPath);
    });

    test('a declared output path and test root are honored verbatim', () {
      final spec = const UseCaseSpec(
        name: 'WatchFeed',
        outputType: 'Feed',
        intentType: 'WatchFeedIntent',
        kind: UseCaseKind.watch,
        dependencies: [],
        outputPath: 'lib/src/usecases/watch_feed.dart',
        testRoot: 'test/domain/',
      );
      expect(spec.resolvedOutputPath, 'lib/src/usecases/watch_feed.dart');
      expect(spec.resolvedTestRoot, 'test/domain');
    });

    test('a missing test root falls back to test', () {
      const spec = UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [],
      );
      expect(spec.resolvedTestRoot, 'test');
    });
  });

  group('UseCaseSpec.problems', () {
    test('a clean ephemeral single-phase spec reports nothing', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: ['ListingRepository'],
        phases: [
          DurablePhase(
            name: 'fetch',
            inputType: 'FetchListingIntent',
            outputType: 'Listing',
            serviceField: 'listingRepository',
            executeMethod: 'fetchListing',
          ),
        ],
      );
      expect(spec.problems, isEmpty);
    });

    test('a durable spec without identity or phases reports both gaps', () {
      final spec = const UseCaseSpec(
        name: 'PlaceOrder',
        outputType: 'Order',
        intentType: 'PlaceOrderIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        durable: true,
      );
      expect(spec.problems, hasLength(2));
      expect(spec.problems.first, contains('no identityFields'));
      expect(spec.problems.last, contains('no phases'));
    });

    test('an ephemeral phase chain must chain its types end to end', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        phases: [
          DurablePhase(
            name: 'first',
            inputType: 'WrongIntent',
            outputType: 'Listing',
            serviceField: 'listingRepository',
            executeMethod: 'fetch',
          ),
          DurablePhase(
            name: 'second',
            inputType: 'WrongPrevious',
            outputType: 'Other',
            serviceField: 'listingRepository',
            executeMethod: 'refresh',
          ),
        ],
      );
      final problems = spec.problems.join('\n');
      expect(problems, contains('ephemeral phase 1 "first"'));
      expect(problems, contains('the use case intentType'));
      expect(problems, contains('ephemeral phase 2 "second"'));
      expect(problems, contains('the previous phase outputType'));
      expect(problems, contains('last ephemeral phase'));
    });

    test('an ephemeral phase cannot call the durable runtime', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        phases: [
          DurablePhase(
            name: 'fetch',
            inputType: 'FetchListingIntent',
            outputType: 'Listing',
            serviceField: 'listingRepository',
            executeMethod: 'fetch',
            call: DurablePhaseCall.phaseRuntime,
          ),
        ],
      );
      expect(
        spec.problems.single,
        contains('"call": "phaseRuntime", which needs the durable runtime'),
      );
    });

    test('phases on a watch archetype name the kind mismatch', () {
      final spec = const UseCaseSpec(
        name: 'WatchFeed',
        outputType: 'Feed',
        intentType: 'WatchFeedIntent',
        kind: UseCaseKind.watch,
        dependencies: [],
        phases: [
          DurablePhase(
            name: 'watch',
            inputType: 'WatchFeedIntent',
            outputType: 'Feed',
            serviceField: 'feedRepository',
            executeMethod: 'watch',
          ),
        ],
      );
      expect(
        spec.problems.single,
        contains('kind "watch" is not "use" or "sync"'),
      );
    });

    test('one template per use case', () {
      final spec = const UseCaseSpec(
        name: 'WatchFeed',
        outputType: 'Feed',
        intentType: 'WatchFeedIntent',
        kind: UseCaseKind.watch,
        dependencies: ['FeedRepository'],
        streaming: UseCaseStreamingSpec(
          serviceField: 'feedRepository',
          sourceMethod: 'watchFeed',
          itemMethod: 'refreshFeed',
        ),
        storeFreshness: UseCaseStoreFreshnessSpec(
          serviceField: 'feedRepository',
          portMethod: 'refreshFeed',
          keyExpression: 'intent.id',
          freshnessWindow: Duration(seconds: 30),
        ),
      );
      final problems = spec.problems.join('\n');
      expect(
        problems,
        contains('declares streaming and storeFreshness: one template per'),
      );
    });

    test('a streaming template is the watch archetype and names a port', () {
      final misnamed = const UseCaseSpec(
        name: 'WatchFeed',
        outputType: 'Feed',
        intentType: 'WatchFeedIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        streaming: UseCaseStreamingSpec(
          serviceField: 'feedRepository',
          sourceMethod: 'watchFeed',
          itemMethod: 'refreshFeed',
        ),
      );
      final problems = misnamed.problems.join('\n');
      expect(problems, contains('kind is "use"'));
      expect(problems, contains('names no injected dependency (none'));
    });

    test('store freshness is the use archetype and names a dependency', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.sync,
        dependencies: ['ListingRepository'],
        storeFreshness: UseCaseStoreFreshnessSpec(
          serviceField: 'feedRepository',
          portMethod: 'refreshFeed',
          keyExpression: 'intent.id',
          freshnessWindow: Duration(seconds: 30),
        ),
      );
      final problems = spec.problems.join('\n');
      expect(problems, contains('kind is "sync"'));
      expect(problems, contains('"feedRepository", which names no injected'));
    });

    test('a durable guard on an ephemeral spec is rejected', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        durableGuard: UseCaseDurableGuardSpec(),
      );
      expect(
        spec.problems.single,
        contains('declares "durableGuard" but is not durable'),
      );
    });

    test('the body extension owns the body', () {
      final durable = const UseCaseSpec(
        name: 'PlaceOrder',
        outputType: 'Order',
        intentType: 'PlaceOrderIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        durable: true,
        identityFields: ['orderId'],
        phases: [
          DurablePhase(
            name: 'place',
            inputType: 'PlaceOrderIntent',
            outputType: 'Order',
            serviceField: 'orderRepository',
            executeMethod: 'place',
          ),
        ],
        bodyExtension: true,
      );
      final ephemeral = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        bodyExtension: true,
        phases: [
          DurablePhase(
            name: 'fetch',
            inputType: 'FetchListingIntent',
            outputType: 'Listing',
            serviceField: 'listingRepository',
            executeMethod: 'fetch',
          ),
        ],
      );
      // A durable spec with phases trips both extension-point guards.
      expect(durable.problems, hasLength(2));
      expect(
        durable.problems.first,
        contains('declares "bodyExtension" on a durable use case'),
      );
      expect(
        durable.problems.last,
        contains('declares "bodyExtension" and "phases"'),
      );
      expect(
        ephemeral.problems.single,
        contains('declares "bodyExtension" and "phases"'),
      );
    });
  });

  group('UseCaseSpec path safety', () {
    test('an escaping output path is rejected', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        outputPath: '../escape.dart',
      );
      expect(
        spec.problems.single,
        contains(
          'has outputPath "../escape.dart", which is not a safe '
          'package-relative path',
        ),
      );
    });

    test('an absolute output path is rejected', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        outputPath: '/etc/passwd.dart',
      );
      expect(spec.problems.single, contains('not a safe package-relative'));
    });

    test('an output path must end with .dart', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        outputPath: 'lib/src/usecases/fetch_listing',
      );
      expect(spec.problems.single, contains('does not end with .dart'));
    });

    test('a test root is normalized without a .dart requirement', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        testRoot: 'test',
      );
      expect(spec.problems, isEmpty);
    });

    test('a backslash-leading test root is rejected', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [],
        testRoot: r'\windows',
      );
      expect(spec.problems.single, contains('has testRoot'));
    });
  });

  group('UseCaseSpec.problems validation hardening (issue 2211)', () {
    test('an empty name is a problem, not a raw RangeError', () {
      final spec = const UseCaseSpec(
        name: '',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: ['ListingRepository'],
      );
      expect(() => spec.problems, returnsNormally);
      expect(spec.problems.join('\n'), contains('name'));
    });

    test('an empty dependency entry is a problem, not a raw RangeError', () {
      final spec = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: [''],
      );
      expect(() => spec.problems, returnsNormally);
      expect(spec.problems.join('\n'), contains('dependenc'));
    });

    test('a *DataSource or *Provider dependency is rejected (ZFA005)', () {
      final dataSource = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: ['ListingDataSource'],
      );
      final provider = const UseCaseSpec(
        name: 'FetchListing',
        outputType: 'Listing',
        intentType: 'FetchListingIntent',
        kind: UseCaseKind.use,
        dependencies: ['ListingProvider'],
      );
      expect(dataSource.problems.join('\n'), contains('DataSource'));
      expect(provider.problems.join('\n'), contains('Provider'));
    });
  });
}
