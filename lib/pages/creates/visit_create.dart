import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/visit_create_controller.dart';
import 'package:getx_b_dental/pages/cards/patient_card.dart';
import 'package:getx_b_dental/pages/widgets/form_page.dart';

class VisitCreate extends StatelessWidget {
  VisitCreate({super.key}) {
    controller = Get.put(VisitCreateController(), tag: tag);
  }

  // Each open page needs its own controller.
  final String tag = UniqueKey().toString();
  late final VisitCreateController controller;
  final FocusNode phoneFocus = FocusNode();
  final FocusNode descriptionFocus = FocusNode();

  Widget _watch(String id, Widget Function(VisitCreateController) builder) =>
      GetBuilder<VisitCreateController>(tag: tag, id: id, builder: builder);

  @override
  Widget build(BuildContext context) {
    return _watch(
      'loading_title',
      (controller) => FormPage(
        title: controller.visitId != null ? "Update visit" : "Create visit",
        isLoading: controller.isLoading,
        onSave: controller.createOrUpdateVisit,
        children: [
          TextField(
            controller: controller.nameTextCont,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: "Visit name"),
            onSubmitted: (_) => controller.patientName.isNotEmpty
                ? descriptionFocus.requestFocus()
                : phoneFocus.requestFocus(),
          ),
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
              focusNode: phoneFocus,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: "Patient phone"),
              onSubmitted: (_) => descriptionFocus.requestFocus(),
            ),
          TextField(
            controller: controller.descriptionTextCont,
            focusNode: descriptionFocus,
            textCapitalization: TextCapitalization.sentences,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
                labelText: "Description", alignLabelWithHint: true),
          ),
          TextField(
            controller: controller.chargeTextCont,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration:
                const InputDecoration(labelText: "Charge", suffixText: "SYP"),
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
