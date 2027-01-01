import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/delete_controller.dart';
import 'package:getx_b_dental/controllers/doctor_controller.dart';
import 'package:getx_b_dental/controllers/home_controller.dart';
import 'package:getx_b_dental/controllers/patient_controller.dart';
import 'package:getx_b_dental/controllers/payment_conrtoller.dart';
import 'package:getx_b_dental/controllers/visit_controller.dart';

class Home extends StatelessWidget {
  Home({super.key});

  final doctorController = Get.lazyPut(() => DoctorController(), fenix: true);
  final patientController = Get.lazyPut(() => PatientController(), fenix: true);
  final paymentController = Get.lazyPut(() => PaymentController(), fenix: true);
  final visitController = Get.lazyPut(() => VisitController(), fenix: true);
  final deleteController = Get.lazyPut(() => DeleteController(), fenix: true);
  final HomeController controller = Get.put(HomeController(), permanent: true);

  static const _tabs = [
    ("Doctor", Icons.account_circle_outlined, Icons.account_circle),
    ("Patients", Icons.people_outline, Icons.people),
    ("Visits", Icons.medical_services_outlined, Icons.medical_services),
    ("Payments", Icons.payments_outlined, Icons.payments),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;

    return GetBuilder<HomeController>(builder: (controller) {
      final screen = controller.screens[controller.currentIndex];

      return Scaffold(
        body: !wide
            ? screen
            : Row(
                children: [
                  SafeArea(
                    child: NavigationRail(
                      selectedIndex: controller.currentIndex,
                      onDestinationSelected: controller.changeTabIndex,
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (final (label, icon, selected) in _tabs)
                          NavigationRailDestination(
                            icon: Icon(icon),
                            selectedIcon: Icon(selected),
                            label: Text(label),
                          ),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: screen),
                ],
              ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: controller.currentIndex,
                onDestinationSelected: controller.changeTabIndex,
                destinations: [
                  for (final (label, icon, selected) in _tabs)
                    NavigationDestination(
                      icon: Icon(icon),
                      selectedIcon: Icon(selected),
                      label: label,
                    ),
                ],
              ),
      );
    });
  }
}
