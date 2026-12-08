import 'package:flutter_application_1/controllers/orderscontroller.dart';
import 'package:flutter_application_1/controllers/profilecontroller.dart';
import 'package:flutter_application_1/views/dashboard.dart';
import 'package:flutter_application_1/views/menu.dart';
import 'package:flutter_application_1/views/orders.dart';
import 'package:flutter_application_1/views/profile.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class Homecontroller extends GetxController {
  final RxInt selectedIndex = 0.obs;

  final List<Widget> pages = const [
    DashboardPage(),
    Menu(),
    Orders(),
    Profile(),
  ];

  void setSelected(int index) {
    selectedIndex.value = index;
    // Refresh data whenever the user opens these tabs.
    if (index == 2 || index == 3) Get.find<OrdersController>().fetch();
    if (index == 3) Get.find<ProfileController>().fetch();
  }

  void switchTab(int index) => setSelected(index);
}
