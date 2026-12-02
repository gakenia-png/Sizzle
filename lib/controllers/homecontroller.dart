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
  }

  void switchTab(int index) => setSelected(index);
}
