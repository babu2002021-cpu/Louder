import 'dart:async';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'api.dart';

/// Opens the Razorpay checkout (UPI apps, cards, netbanking) and waits for the result.
class PayService {
  static Future<Map<String, String>> pay({
    required String keyId,
    required String orderId,
    required int amountPaise,
  }) {
    final done = Completer<Map<String, String>>();
    final rz = Razorpay();

    rz.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
      rz.clear();
      if (!done.isCompleted) {
        done.complete({
          'orderId': r.orderId ?? orderId,
          'paymentId': r.paymentId ?? '',
          'signature': r.signature ?? '',
        });
      }
    });
    rz.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      rz.clear();
      if (!done.isCompleted) done.completeError(ApiError(r.message ?? 'Payment was cancelled'));
    });
    rz.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse r) {});

    try {
      rz.open({
        'key': keyId,
        'amount': amountPaise,
        'order_id': orderId,
        'name': 'Louder',
        'description': 'Coins',
        'timeout': 300,
        'theme': {'color': '#16C979'},
      });
    } catch (e) {
      rz.clear();
      if (!done.isCompleted) done.completeError(ApiError('Could not open the payment screen'));
    }
    return done.future;
  }
}
