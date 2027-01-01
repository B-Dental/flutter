import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/patient_controller.dart';
import 'package:getx_b_dental/pages/cards/patient_card.dart';
import 'package:getx_b_dental/pages/widgets/page_body.dart';
import 'package:getx_b_dental/pages/widgets/record_list.dart';

class Patient extends StatelessWidget {
  Patient({super.key});

  final PatientController controller = Get.find();
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Patients'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed("/patient/create"),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add patient'),
      ),
      body: GetBuilder<PatientController>(
        // Coming back to this tab, the box shows the search still in effect.
        initState: (_) =>
            searchController.text = Get.find<PatientController>().query,
        builder: (controller) => Column(
          children: [
            PageBodyRow(
              child: TextField(
                controller: searchController,
                onChanged: controller.filterPatients,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search by name or phone',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: RecordList(
                loaded: controller.loaded,
                error: controller.error,
                onRefresh: controller.getInfo,
                emptyIcon: Icons.person_search,
                emptyMessage: controller.patients.isEmpty
                    ? 'No patients yet. Add your first one.'
                    : 'No patient matches your search.',
                itemCount: controller.filteredPatients.length,
                itemBuilder: (context, i) {
                  final p = controller.filteredPatients[i];
                  return PatientCard(p['id'], p['name'], p['phone'],
                      p['sex'] == "Male" ? 1 : 0);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
