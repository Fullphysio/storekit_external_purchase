/// Apple StoreKit External Purchase Custom Link APIs for Flutter (iOS only).
library;

export 'storekit_external_purchase_platform_interface.dart'
    show
        NoticeType,
        TokenType,
        NoticeResult,
        Token,
        AgeRangeResponse,
        AgeRangeShared,
        AgeRangeDeclined,
        AgeRangeDeclaration;
import 'storekit_external_purchase_platform_interface.dart';

/// Entry point to StoreKit's `ExternalPurchaseCustomLink` and related APIs.
///
/// Calls made on an iOS version below an API's minimum throw a
/// `PlatformException` with code `UNSUPPORTED_API`.
class StorekitExternalPurchase {
  /// The App Store storefront country code (ISO 3166-1 alpha-3, e.g. `FRA`),
  /// or `null` when unavailable or below iOS 15.
  Future<String?> getCountryCode() {
    return StorekitExternalPurchasePlatform.instance.getCountryCode();
  }

  /// Whether the app can link out to an external purchase on this device
  /// (`ExternalPurchaseCustomLink.isEligible`, iOS 18.1+).
  Future<bool> isEligible() {
    return StorekitExternalPurchasePlatform.instance.isEligible();
  }

  /// Where this copy of the app comes from, as StoreKit's
  /// `AppTransaction.environment` raw value (iOS 16+): `Production` for the
  /// App Store, `Sandbox` for TestFlight and App Review, `Xcode` for a local
  /// build. Throws `UNSUPPORTED_API` below iOS 16 and `APP_TRANSACTION_FAILED`
  /// when StoreKit cannot load the app transaction.
  Future<String> appTransactionEnvironment() {
    return StorekitExternalPurchasePlatform.instance
        .appTransactionEnvironment();
  }

  /// Whether the person is allowed to make payments
  /// (`AppStore.canMakePayments`, iOS 15+).
  Future<bool> canMakePayments() {
    return StorekitExternalPurchasePlatform.instance.canMakePayments();
  }

  /// Presents Apple's system disclosure sheet before linking out
  /// (`ExternalPurchaseCustomLink.showNotice(type:)`, iOS 18.1+).
  ///
  /// Only continue to the external purchase when this returns
  /// [NoticeResult.continued].
  Future<NoticeResult> showNotice(NoticeType noticeType) {
    return StorekitExternalPurchasePlatform.instance.showNotice(noticeType);
  }

  /// A token to report to Apple's External Purchase Server API
  /// (`ExternalPurchaseCustomLink.token(for:)`, iOS 18.1+), or `null` when
  /// StoreKit has none of this type for the current person.
  Future<Token?> token(TokenType tokenType) {
    return StorekitExternalPurchasePlatform.instance.token(tokenType);
  }

  /// Asks the person to share their age range
  /// (`AgeRangeService.requestAgeRange(ageGates:_:_:in:)`, iOS 26+).
  ///
  /// Pass one to three increasing age gates, such as `[18]`. The system shows
  /// a sheet the first time and caches the answer. Requires the
  /// `com.apple.developer.declared-age-range` entitlement.
  ///
  /// `AgeRangeService.Error` is thrown as a `PlatformException` with code
  /// `AGE_RANGE_NOT_AVAILABLE`, `AGE_RANGE_INVALID_REQUEST`, or
  /// `AGE_RANGE_UNAVAILABLE` for cases added after iOS 26.0 (declined
  /// onboarding, ineligible account, network); `details` names the case.
  Future<AgeRangeResponse> requestAgeRange(List<int> ageGates) {
    return StorekitExternalPurchasePlatform.instance.requestAgeRange(ageGates);
  }
}
