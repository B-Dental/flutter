import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/visit_controller.dart';
import 'package:getx_b_dental/pages/cards/visit_card.dart';
import 'package:getx_b_dental/pages/widgets/record_list.dart';

class Visit extends StatelessWidget {
  Visit({super.key});

  final VisitController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Visits'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed("/visit/create"),
        icon: const Icon(Icons.add),
        label: const Text('Add visit'),
      ),
      body: GetBuilder<VisitController>(
        builder: (controller) => RecordList(
          loaded: controller.loaded,
          error: controller.error,
          onRefresh: controller.getInfo,
          emptyIcon: Icons.medical_services_outlined,
          emptyMessage: 'No visits yet. Add your first one.',
          itemCount: controller.visits.length,
          itemBuilder: (context, i) {
            final item = controller.visits[i];
            return VisitCard(
                item['id'],
                item['name'],
                double.parse(item['charge'].toString()),
                DateTime.parse(item['date']));
          },
        ),
      ),
    );
  }
}
