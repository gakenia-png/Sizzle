import 'dart:convert';

import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:http/http.dart' as http;

class Menucontroller extends GetxController {
  var menu = [].obs;
  var isLoading = true.obs;
  var errorMessage = "".obs;
  Future<void> getMenu() async {
    final response = await http.post(
      Uri.parse("http://localhost/SIZZLE_api/showmenu.php"),
    );
    if (response.statusCode == 200) {
      isLoading.value = false;
      var responseData = json.decode(response.body);
      var menuData = responseData['data'];
      menu.value = menuData;
    } else {
      errorMessage.value = "Failed to load menu.";
      isLoading.value = false;
    }
  }
}
