import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/routes.dart';
import 'package:flutter_application_1/controllers/cartcontroller.dart';
import 'package:flutter_application_1/controllers/homecontroller.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:flutter_application_1/controllers/menucontroller.dart';
import 'package:flutter_application_1/controllers/orderscontroller.dart';
import 'package:flutter_application_1/controllers/profilecontroller.dart';
import 'package:get_storage/get_storage.dart';
// ignore: unused_import
import 'package:flutter_application_1/views/login.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

TextEditingController usernameController = TextEditingController();
TextEditingController passwordController = TextEditingController();
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  Get.put(Logincontroller());
  Get.put(CartController());
  Get.put(Menucontroller());
  Get.put(OrdersController());
  Get.put(ProfileController());
  Get.put(Homecontroller());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
      initialRoute: '/',
      getPages: myRoutes,
    );
  }
}
