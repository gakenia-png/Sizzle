import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:get_storage/get_storage.dart';

class Logincontroller extends GetxController {
  // Declare an object(store) to store the username or access our database
  final store = GetStorage();
  var username = "".obs;
  void saveUsername(String username) {
    this.username.value = username;
    store.write("username", username);
  }

  void saveUserId(int id) => store.write("user_id", id);

  int readUserId() => store.read("user_id") ?? 0;

  /// Forget the signed-in user (the email stays remembered for the login box).
  void logout() => store.remove("user_id");

  String readUsername() {
    return store.read("username") ?? "";
  }
}
