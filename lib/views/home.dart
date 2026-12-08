import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:flutter_application_1/controllers/homecontroller.dart';
import 'package:get/get.dart';
import 'package:molten_navigationbar_flutter/molten_navigationbar_flutter.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    // Safe to call Get.put repeatedly thanks to fenix/permanent behavior,
    // but since you already declared it globally, this just retrieves it.
    final homeController = Get.find<Homecontroller>();

    return Scaffold(
      // ---- Body: swap pages without losing state ----
      body: Obx(
        () => IndexedStack(
          index: homeController.selectedIndex.value,
          children: homeController.pages,
        ),
      ),

      // ---- Your existing Molten bar ----
      bottomNavigationBar: Obx(
        () => MoltenBottomNavigationBar(
          selectedIndex: homeController.selectedIndex.value,
          onTabChange: homeController.setSelected,
          barColor: AppColors.primary,
          domeCircleColor: homeController.selectedIndex.value == 2
              ? Colors.white
              : AppColors.primary,
          tabs: [
            _tab(Icons.dashboard, 0, homeController),
            _tab(Icons.category, 1, homeController),
            _tab(Icons.list, 2, homeController),
            _tab(Icons.person, 3, homeController),
          ],
        ),
      ),
    );
  }

  MoltenTab _tab(IconData icon, int index, Homecontroller c) {
    return MoltenTab(
      icon: Icon(
        icon,
        color: c.selectedIndex.value == index
            ? AppColors.primary
            : Colors.white,
      ),
    );
  }
}
