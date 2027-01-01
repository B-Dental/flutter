import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/doctor_controller.dart';
import 'package:getx_b_dental/pages/cards/visit_card.dart';
import 'package:getx_b_dental/pages/widgets/page_body.dart';
import 'package:getx_b_dental/pages/widgets/section.dart';
import 'package:getx_b_dental/pages/widgets/status_view.dart';
import 'package:getx_b_dental/utils/amount.dart';

class Doctor extends StatelessWidget {
  Doctor({super.key});

  final DoctorController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My profile'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: controller.logOut,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: GetBuilder<DoctorController>(builder: (controller) {
        if (!controller.loaded) {
          return controller.error == null
              ? const Center(child: CircularProgressIndicator())
              : StatusView(
                  icon: Icons.cloud_off,
                  message: controller.error!,
                  onRetry: controller.getUserInfo);
        }
        return RefreshIndicator(
          onRefresh: controller.getUserInfo,
          child: PageBody(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                InfoCard(children: [
                  LabeledValue(controller.phone, 'Dr. ${controller.name}',
                      large: true),
                  LabeledValue('Dues', formatAmount(controller.dues),
                      large: true),
                ]),
                const SizedBox(height: 16),
                Section(
                  title: 'Visits',
                  emptyMessage: 'No visits yet.',
                  children: [
                    for (final v in controller.visits)
                      VisitCard(
                          v['id'],
                          v['name'],
                          double.parse(v['charge'].toString()),
                          DateTime.parse(v['date'])),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
