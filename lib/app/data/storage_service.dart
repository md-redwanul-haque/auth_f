import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../modules/home/model.dart';
class StorageService {
  static const String _accountsKey = 'totp_accounts';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // Save all accounts
  Future<void> saveAccounts(List<AccountModel> accounts) async {
    final jsonList = accounts.map((account) => account.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _storage.write(key: _accountsKey, value: jsonString);
  }

  // Get all accounts
  Future<List<AccountModel>> getAccounts() async {
    try {
      final jsonString = await _storage.read(key: _accountsKey);
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => AccountModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Add a new account
  Future<void> addAccount(AccountModel account) async {
    final accounts = await getAccounts();
    accounts.add(account);
    await saveAccounts(accounts);
  }

  // Delete an account
  Future<void> deleteAccount(String id) async {
    final accounts = await getAccounts();
    accounts.removeWhere((account) => account.id == id);
    await saveAccounts(accounts);
  }

  // Clear all data
  Future<void> clearAll() async {
    await _storage.delete(key: _accountsKey);
  }
}