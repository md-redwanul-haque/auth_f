import 'dart:async';

import 'package:get/get.dart';
import 'package:otp/otp.dart';

import '../../../data/storage_service.dart';
import '../model.dart';

class AuthController extends GetxController {
  //TODO: Implement HomeController

  final StorageService _storageService = StorageService();

  final RxList<AccountModel> accounts = <AccountModel>[].obs;
  final RxInt remainingSeconds = 30.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    loadAccounts();
    startTimer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  // Load accounts from storage
  Future<void> loadAccounts() async {
    final loadedAccounts = await _storageService.getAccounts();
    accounts.value = loadedAccounts;
  }

  // Generate OTP for an account
  String generateOTP(AccountModel account) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return OTP.generateTOTPCodeString(
      account.secret,
      now,
      length: account.digits,
      interval: account.period,
      algorithm: Algorithm.SHA1,
      isGoogle: true,
    );
  }

  // Add account from QR code
  Future<bool> addAccountFromQR(String qrData) async {
    try {
      final uri = Uri.parse(qrData);

      if (uri.scheme != 'otpauth' || uri.host != 'totp') {
        Get.snackbar('Error', 'Invalid QR code format');
        return false;
      }

      final secret = uri.queryParameters['secret'];
      if (secret == null || secret.isEmpty) {
        Get.snackbar('Error', 'No secret found in QR code');
        return false;
      }

      final pathSegments = uri.path.split(':');
      String issuer = uri.queryParameters['issuer'] ?? '';
      String accountName = '';

      if (pathSegments.length > 1) {
        issuer = issuer.isEmpty ? pathSegments[0].replaceAll('/', '') : issuer;
        accountName = pathSegments[1];
      } else {
        accountName = uri.path.replaceAll('/', '');
      }

      final period = int.tryParse(uri.queryParameters['period'] ?? '30') ?? 30;
      final digits = int.tryParse(uri.queryParameters['digits'] ?? '6') ?? 6;

      final account = AccountModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        issuer: issuer,
        accountName: accountName,
        secret: secret,
        period: period,
        digits: digits,
      );

      await _storageService.addAccount(account);
      await loadAccounts();

      Get.back();
      Get.snackbar('Success', 'Account added successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add account: $e');
      return false;
    }
  }

  // Delete an account
  Future<void> deleteAccount(String id) async {
    await _storageService.deleteAccount(id);
    await loadAccounts();
    Get.snackbar('Success', 'Account deleted');
  }

  // Start timer for OTP refresh
  void startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now().second;
      remainingSeconds.value = 30 - (now % 30);
    });
  }
}
