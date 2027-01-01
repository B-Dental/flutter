import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/patient_details_controller.dart';
import 'package:getx_b_dental/pages/cards/payment_card.dart';
import 'package:getx_b_dental/pages/cards/visit_card.dart';
import 'package:getx_b_dental/pages/widgets/details_page.dart';
import 'package:getx_b_dental/pages/widgets/section.dart';
import 'package:getx_b_dental/utils/amount.dart';

class PatientDetails extends StatelessWidget {
  PatientDetails({super.key}) {
    controller = Get.put(PatientDetailsController(), tag: tag);
  }

  // Each open page needs its own controller, so a page opened from another
  // record does not show that first record again.
  final String tag = UniqueKey().toString();
  late final PatientDetailsController controller;

  void _create(String type) => Get.toNamed("/$type/create", arguments: {
        'patientId': controller.id,
        'patient_name': controller.name,
        'patient_phone': controller.phone,
        'patient_sex': controller.sex,
      });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PatientDetailsController>(
      tag: tag,
      builder: (controller) => DetailsPage(
        type: 'patient',
        id: controller.id,
        loaded: controller.loaded,
        error: controller.error,
        onRetry: controller.getInfo,
        onEdit: () =>
            Get.toNamed("/patient/create", arguments: {'id': controller.id}),
        builder: (context) => [
          InfoCard(children: [
            LabeledValue(controller.phone, controller.name, large: true),
            Wrap(spacing: 32, runSpacing: 16, children: [
              LabeledValue('Dues', formatAmount(controller.dues)),
              LabeledValue('Birthdate', controller.birthdate),
              LabeledValue('Sex', controller.sex),
            ]),
          ]),
          const SizedBox(height: 16),
          Section(
            title: 'Visits',
            emptyMessage: 'No visits yet.',
            action: TextButton.icon(
              onPressed: () => _create('visit'),
              icon: const Icon(Icons.add),
              label: const Text('Add visit'),
            ),
            children: [
              for (final v in controller.visits)
                VisitCard(
                    v['id'],
                    v['name'],
                    double.parse(v['charge'].toString()),
                    DateTime.parse(v['date'])),
            ],
          ),
          const SizedBox(height: 16),
          Section(
            title: 'Payments',
            emptyMessage: 'No payments yet.',
            action: TextButton.icon(
              onPressed: () => _create('payment'),
              icon: const Icon(Icons.add),
              label: const Text('Add payment'),
            ),
            children: [
              for (final p in controller.payments)
                PaymentCard(
                    p['id'],
                    controller.name,
                    p['Doctor']['name'],
                    double.parse(p['amount'].toString()),
                    DateTime.parse(p['date']),
                    showPatient: false),
            ],
          ),
        ],
      ),
    );
  }
}
