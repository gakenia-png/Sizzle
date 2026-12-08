import 'dart:convert';

import 'package:flutter_application_1/configs/api_config.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ProfileController extends GetxController {
  final name = ''.obs;
  final email = ''.obs;
  final phone = ''.obs;
  final address = ''.obs;
  final isLoading = false.obs;

  /// Name if the user gave one, otherwise the part of the email before "@".
  String get displayName {
    if (name.value.trim().isNotEmpty) return name.value.trim();
    final e = email.value.isNotEmpty
        ? email.value
        : Get.find<Logincontroller>().readUsername();
    final local = e.split('@').first;
    if (local.isEmpty) return 'Guest';
    return local[0].toUpperCase() + local.substring(1);
  }

  String get initial => displayName[0].toUpperCase();

  Future<void> fetch() async {
    final login = Get.find<Logincontroller>();
    final uid = login.readUserId();
    email.value = login.readUsername();
    if (uid <= 0) return;
    isLoading.value = true;
    try {
      final res = await http
          .get(Uri.parse(ApiConfig.url('get_profile.php?user_id=$uid')))
          .timeout(const Duration(seconds: 15));
      final body = jsonDecode(res.body);
      if (body['status'] == 'success') {
        final d = body['data'];
        final serverName = (d['name'] ?? '').toString();
        if (serverName.isNotEmpty) name.value = serverName;
        email.value = (d['email'] ?? email.value).toString();
        phone.value = (d['phone'] ?? '').toString();
        address.value = (d['address'] ?? '').toString();
      }
    } catch (_) {
      // keep whatever we already have (the email from login)
    } finally {
      isLoading.value = false;
    }
  }

  /// Returns null on success, otherwise an error message.
  Future<String?> save(String newName, String newPhone, String newAddress) async {
    final uid = Get.find<Logincontroller>().readUserId();
    try {
      final res = await http
          .post(
            Uri.parse(ApiConfig.url('update_profile.php')),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'user_id': uid,
              'name': newName,
              'phone': newPhone,
              'address': newAddress,
            }),
          )
          .timeout(const Duration(seconds: 15));
      final body = jsonDecode(res.body);
      if (body['status'] == 'success') {
        name.value = newName;
        phone.value = newPhone;
        address.value = newAddress;
        return null;
      }
      return body['message']?.toString() ?? 'Could not save profile';
    } catch (e) {
      return 'Could not reach the server: $e';
    }
  }

  void clear() {
    name.value = '';
    email.value = '';
    phone.value = '';
    address.value = '';
  }
}
