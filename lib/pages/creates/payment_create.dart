import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/payment_create_controller.dart';
import 'package:getx_b_dental/pages/cards/patient_card.dart';
import 'package:getx_b_dental/pages/widgets/form_page.dart';

class PaymentCreate extends StatelessWidget {
  PaymentCreate({super.key}) {
    controller = Get.put(PaymentCreateController(), tag: tag);
  }

  // Each open page needs its own controller.
  final String tag = UniqueKey().toString();
  late final PaymentCreateController controller;
  final FocusNode amountFocus = FocusNode();

  Widget _watch(String id, Widget Function(PaymentCreateController) builder) =>
      GetBuilder<PaymentCreateController>(tag: tag, id: id, builder: builder);

  @override
  Widget build(BuildContext context) {
    return _watch(
      'loading_title',
      (controller) => FormPage(
        title:
            controller.paymentId != null ? "Update payment" : "Create payment",
        isLoading: controller.isLoading,
        onSave: controller.createOrUpdatePayment,
        children: [
          if (controller.patientName.isNotEmpty)
            PatientCard(
                controller.patientId!,
                controller.patientName,
                controller.patientPhone,
                controller.patientSex == "Male" ? 1 : 0)
          else
            TextField(
              keyboardType: TextInputType.phone,
              controller: controller.phoneTextCont,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: "Patient phone"),
              onSubmitted: (_) => amountFocus.requestFocus(),
            ),
          TextField(
            focusNode: amountFocus,
            controller: controller.amountTextCont,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration:
                const InputDecoration(labelText: "Amount", suffixText: "SYP"),
          ),
          _watch(
            'date',
            (controller) => DateField(
              label: 'Date',
              date: controller.selectedDate,
              onPicked: controller.setDate,
            ),
          ),
        ],
      ),
    );
  }
}
