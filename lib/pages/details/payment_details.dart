import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/payment_details_controller.dart';
import 'package:getx_b_dental/pages/cards/patient_card.dart';
import 'package:getx_b_dental/pages/widgets/details_page.dart';
import 'package:getx_b_dental/pages/widgets/section.dart';
import 'package:getx_b_dental/utils/amount.dart';

class PaymentDetails extends StatelessWidget {
  PaymentDetails({super.key}) {
    controller = Get.put(PaymentDetailsController(), tag: tag);
  }

  // Each open page needs its own controller, so a page opened from another
  // record does not show that first record again.
  final String tag = UniqueKey().toString();
  late final PaymentDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PaymentDetailsController>(
      tag: tag,
      builder: (controller) => DetailsPage(
        type: 'payment',
        id: controller.id,
        loaded: controller.loaded,
        error: controller.error,
        onRetry: controller.getInfo,
        onEdit: () => Get.toNamed("/payment/create", arguments: {
          'id': controller.id,
          'patientId': controller.patientId
        }),
        builder: (context) => [
          InfoCard(children: [
            LabeledValue('Amount', formatAmount(controller.amount),
                large: true),
            Wrap(spacing: 32, runSpacing: 16, children: [
              LabeledValue('Date', controller.date.substring(0, 10)),
              LabeledValue('Doctor', 'Dr. ${controller.doctorName}'),
            ]),
          ]),
          const SizedBox(height: 16),
          Section(title: 'Patient', emptyMessage: '', children: [
            PatientCard(
                controller.patientId,
                controller.patientName,
                controller.patientPhone,
                controller.patientSex == "Male" ? 1 : 0),
          ]),
        ],
      ),
    );
  }
}
