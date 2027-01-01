import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/visit_details_controller.dart';
import 'package:getx_b_dental/pages/cards/image_card.dart';
import 'package:getx_b_dental/pages/cards/patient_card.dart';
import 'package:getx_b_dental/pages/widgets/details_page.dart';
import 'package:getx_b_dental/pages/widgets/section.dart';
import 'package:getx_b_dental/utils/amount.dart';

class VisitDetails extends StatelessWidget {
  VisitDetails({super.key}) {
    controller = Get.put(VisitDetailsController(), tag: tag);
  }

  // Each open page needs its own controller, so a page opened from another
  // record does not show that first record again.
  final String tag = UniqueKey().toString();
  late final VisitDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VisitDetailsController>(
      tag: tag,
      builder: (controller) => DetailsPage(
        type: 'visit',
        id: controller.id,
        loaded: controller.loaded,
        error: controller.error,
        onRetry: controller.getInfo,
        onEdit: () => Get.toNamed("/visit/create", arguments: {
          'id': controller.id,
          'patientId': controller.patientId
        }),
        builder: (context) => [
          InfoCard(children: [
            LabeledValue('Visit', controller.name, large: true),
            Wrap(spacing: 32, runSpacing: 16, children: [
              LabeledValue('Charge', formatAmount(controller.charge)),
              LabeledValue('Date', controller.date.substring(0, 10)),
              LabeledValue('Doctor', 'Dr. ${controller.doctorName}'),
            ]),
            LabeledValue('Description', controller.description),
          ]),
          const SizedBox(height: 16),
          Section(title: 'Patient', emptyMessage: '', children: [
            PatientCard(
                controller.patientId,
                controller.patientName,
                controller.patientPhone,
                controller.patientSex == "Male" ? 1 : 0),
          ]),
          const SizedBox(height: 8),
          Section(
            title: 'Case photos',
            emptyMessage: 'No photos yet.',
            action: TextButton.icon(
              onPressed: controller.uploadCasePhoto,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Add photo'),
            ),
            children: [
              if (controller.casePhotos.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 12,
                    children: [
                      for (final cp in controller.casePhotos)
                        ImageCard(
                            id: cp['id'],
                            date: cp['date'],
                            imageUrl: cp['imageUrl'],
                            type: cp['type']),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
