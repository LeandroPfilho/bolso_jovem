import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as purchases;

class RevenueCatService {
  RevenueCatService._();

  static const String entitlementId = 'pro';
  static const String _apiKey = 'test_HqRRGHJbLbeiHVYNQWOiplZrjmW';

  static bool _isConfigured = false;

  static Future<void> initialize() async {
    if (_isConfigured) return;

    await purchases.Purchases.setLogLevel(purchases.LogLevel.debug);

    final configuration = purchases.PurchasesConfiguration(_apiKey)
      ..appUserID = FirebaseAuth.instance.currentUser?.uid;

    await purchases.Purchases.configure(configuration);
    _isConfigured = true;
  }

  static Future<void> ensureConfigured() async {
    if (!_isConfigured) {
      await initialize();
    }
  }

  static Future<void> loginUser(String uid) async {
    await ensureConfigured();
    await purchases.Purchases.logIn(uid);
  }

  static Future<void> logoutUser() async {
    if (!_isConfigured) return;
    await purchases.Purchases.logOut();
  }

  static Future<purchases.CustomerInfo> getCustomerInfo() async {
    await ensureConfigured();
    return purchases.Purchases.getCustomerInfo();
  }

  static Future<List<purchases.Package>> getAvailablePackages() async {
    await ensureConfigured();
    final offerings = await purchases.Purchases.getOfferings();
    return offerings.current?.availablePackages ?? const [];
  }

  static Future<purchases.CustomerInfo> purchasePackage(
    purchases.Package package,
  ) async {
    await ensureConfigured();
    final purchaseResult = await purchases.Purchases.purchase(
      purchases.PurchaseParams.package(package),
    );
    return purchaseResult.customerInfo;
  }

  static Future<purchases.CustomerInfo> restorePurchases() async {
    await ensureConfigured();
    return purchases.Purchases.restorePurchases();
  }

  static bool isPro(purchases.CustomerInfo customerInfo) {
    return customerInfo.entitlements.active.containsKey(entitlementId);
  }

  static String errorMessage(Object error) {
    if (error is PlatformException) {
      final code = purchases.PurchasesErrorHelper.getErrorCode(error);
      if (code == purchases.PurchasesErrorCode.purchaseCancelledError) {
        return 'Compra cancelada.';
      }
      if (code == purchases.PurchasesErrorCode.productNotAvailableForPurchaseError) {
        return 'Produto Pro indisponível para compra. Confira a Offering e o produto no RevenueCat.';
      }
      if (code == purchases.PurchasesErrorCode.configurationError) {
        return 'RevenueCat não configurado corretamente. Confira API Key, Offering e Entitlement pro.';
      }
      return error.message ?? 'Falha no RevenueCat: ${error.code}.';
    }
    return error.toString();
  }
}
