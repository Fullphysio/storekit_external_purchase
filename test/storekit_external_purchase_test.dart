import 'package:flutter_test/flutter_test.dart';
import 'package:storekit_external_purchase/storekit_external_purchase.dart';
import 'package:storekit_external_purchase/storekit_external_purchase_platform_interface.dart';
import 'package:storekit_external_purchase/storekit_external_purchase_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockStorekitExternalPurchasePlatform
    with MockPlatformInterfaceMixin
    implements StorekitExternalPurchasePlatform {
  int getCountryCodeCallCount = 0;
  int isEligibleCallCount = 0;
  int canMakePaymentsCallCount = 0;
  int showNoticeCallCount = 0;
  int tokenCallCount = 0;
  int requestAgeRangeCallCount = 0;

  @override
  Future<String?> getCountryCode() async {
    getCountryCodeCallCount++;
    return 'US';
  }

  @override
  Future<bool> isEligible() async {
    isEligibleCallCount++;
    return true;
  }

  @override
  Future<bool> canMakePayments() async {
    canMakePaymentsCallCount++;
    return true;
  }

  @override
  Future<NoticeResult> showNotice(NoticeType noticeType) async {
    showNoticeCallCount++;
    return NoticeResult.continued;
  }

  @override
  Future<Token?> token(TokenType tokenType) async {
    tokenCallCount++;
    return Token('mock-token');
  }

  @override
  Future<AgeRangeResponse> requestAgeRange(List<int> ageGates) async {
    requestAgeRangeCallCount++;
    return const AgeRangeShared(lowerBound: 18);
  }

  @override
  Future<String> appTransactionEnvironment() async => 'Sandbox';
}

class MockStorekitExternalPurchasePlatformNull
    with MockPlatformInterfaceMixin
    implements StorekitExternalPurchasePlatform {
  @override
  Future<String?> getCountryCode() => Future.value(null);

  @override
  Future<bool> isEligible() => Future.value(false);

  @override
  Future<String> appTransactionEnvironment() => Future.value('Production');

  @override
  Future<bool> canMakePayments() => Future.value(false);

  @override
  Future<NoticeResult> showNotice(NoticeType noticeType) =>
      Future.value(NoticeResult.cancelled);

  @override
  Future<Token?> token(TokenType tokenType) => Future.value(null);

  @override
  Future<AgeRangeResponse> requestAgeRange(List<int> ageGates) =>
      Future.value(const AgeRangeDeclined());
}

void main() {
  final StorekitExternalPurchasePlatform initialPlatform =
      StorekitExternalPurchasePlatform.instance;

  group('StorekitExternalPurchase Main Plugin Class', () {
    test('$MethodChannelStorekitExternalPurchase is the default instance', () {
      expect(
        initialPlatform,
        isInstanceOf<MethodChannelStorekitExternalPurchase>(),
      );
    });

    group('getCountryCode', () {
      test('returns value when available', () async {
        StorekitExternalPurchase plugin = StorekitExternalPurchase();
        MockStorekitExternalPurchasePlatform fakePlatform =
            MockStorekitExternalPurchasePlatform();
        StorekitExternalPurchasePlatform.instance = fakePlatform;

        final result = await plugin.getCountryCode();
        expect(result, 'US');
        expect(fakePlatform.getCountryCodeCallCount, 1);
      });

      test('returns null when not available', () async {
        StorekitExternalPurchase plugin = StorekitExternalPurchase();
        MockStorekitExternalPurchasePlatformNull fakePlatform =
            MockStorekitExternalPurchasePlatformNull();
        StorekitExternalPurchasePlatform.instance = fakePlatform;

        final result = await plugin.getCountryCode();
        expect(result, null);
      });
    });

    group('isEligible', () {
      test('returns true when available', () async {
        StorekitExternalPurchase plugin = StorekitExternalPurchase();
        MockStorekitExternalPurchasePlatform fakePlatform =
            MockStorekitExternalPurchasePlatform();
        StorekitExternalPurchasePlatform.instance = fakePlatform;

        final result = await plugin.isEligible();
        expect(result, true);
        expect(fakePlatform.isEligibleCallCount, 1);
      });
    });

    group('canMakePayments', () {
      test('returns true when payments can be made', () async {
        StorekitExternalPurchase plugin = StorekitExternalPurchase();
        MockStorekitExternalPurchasePlatform fakePlatform =
            MockStorekitExternalPurchasePlatform();
        StorekitExternalPurchasePlatform.instance = fakePlatform;

        final result = await plugin.canMakePayments();
        expect(result, true);
        expect(fakePlatform.canMakePaymentsCallCount, 1);
      });
    });

    group('showNotice', () {
      test('returns cancelled when user cancels', () async {
        StorekitExternalPurchase plugin = StorekitExternalPurchase();
        MockStorekitExternalPurchasePlatformNull fakePlatform =
            MockStorekitExternalPurchasePlatformNull();
        StorekitExternalPurchasePlatform.instance = fakePlatform;

        final result = await plugin.showNotice(NoticeType.browser);
        expect(result, NoticeResult.cancelled);
      });
    });

    group('token', () {
      test('returns token when available', () async {
        StorekitExternalPurchase plugin = StorekitExternalPurchase();
        MockStorekitExternalPurchasePlatform fakePlatform =
            MockStorekitExternalPurchasePlatform();
        StorekitExternalPurchasePlatform.instance = fakePlatform;

        final result = await plugin.token(TokenType.acquisition);
        expect(result, isNotNull);
        expect(result!.value, 'mock-token');
        expect(fakePlatform.tokenCallCount, 1);
      });

      test('returns null when not available', () async {
        StorekitExternalPurchase plugin = StorekitExternalPurchase();
        MockStorekitExternalPurchasePlatformNull fakePlatform =
            MockStorekitExternalPurchasePlatformNull();
        StorekitExternalPurchasePlatform.instance = fakePlatform;

        final result = await plugin.token(TokenType.acquisition);
        expect(result, null);
      });
    });

    group('requestAgeRange', () {
      test('returns the shared range', () async {
        StorekitExternalPurchase plugin = StorekitExternalPurchase();
        MockStorekitExternalPurchasePlatform fakePlatform =
            MockStorekitExternalPurchasePlatform();
        StorekitExternalPurchasePlatform.instance = fakePlatform;

        expect(
          await plugin.requestAgeRange([18]),
          const AgeRangeShared(lowerBound: 18),
        );
        expect(fakePlatform.requestAgeRangeCallCount, 1);
      });

      test('returns declined', () async {
        StorekitExternalPurchase plugin = StorekitExternalPurchase();
        StorekitExternalPurchasePlatform.instance =
            MockStorekitExternalPurchasePlatformNull();

        expect(await plugin.requestAgeRange([18]), const AgeRangeDeclined());
      });
    });

    tearDown(() {
      StorekitExternalPurchasePlatform.instance = initialPlatform;
    });
  });
}
