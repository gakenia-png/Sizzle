import 'dart:convert';

import 'package:flutter_application_1/configs/api_config.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

/// Loads the menu once and shares it with the Menu tab and the Dashboard.
class Menucontroller extends GetxController {
  final menu = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final selectedCategory = 'All'.obs;
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    getMenu();
  }

  List<Map<String, dynamic>> get filtered {
    final q = searchQuery.value.trim().toLowerCase();
    return menu.where((item) {
      final okCat = selectedCategory.value == 'All' ||
          item['category'] == selectedCategory.value;
      final okSearch = q.isEmpty ||
          item['name'].toString().toLowerCase().contains(q) ||
          item['description'].toString().toLowerCase().contains(q);
      return okCat && okSearch;
    }).toList();
  }

  Future<void> getMenu() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await http
          .get(Uri.parse(ApiConfig.url('getmenu.php')))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        errorMessage.value = 'Server returned ${response.statusCode}';
        return;
      }
      final body = jsonDecode(response.body);
      if (body['success'] != 1) {
        errorMessage.value = 'Server error: ${body['message'] ?? 'unknown'}';
        return;
      }
      menu.value = (body['data'] as List).map<Map<String, dynamic>>((i) {
        return {
          'id': int.tryParse(i['id'].toString()) ?? 0,
          'name': (i['name'] ?? 'Unknown').toString(),
          'description': (i['description'] ?? '').toString(),
          'price': double.tryParse(i['price'].toString()) ?? 0.0,
          'rating': double.tryParse(i['rating'].toString()) ?? 4.5,
          'category': (i['category'] ?? 'All').toString(),
          'image_url': ApiConfig.imageUrl(i['image_url']?.toString()),
        };
      }).toList();
    } on FormatException {
      errorMessage.value =
          'The server did not return valid JSON. Open ${ApiConfig.url('getmenu.php')} in a browser to see the PHP error.';
    } catch (e) {
      errorMessage.value =
          'Could not reach ${ApiConfig.baseUrl}. Is Apache running in XAMPP?\n$e';
    } finally {
      isLoading.value = false;
    }
  }
}
