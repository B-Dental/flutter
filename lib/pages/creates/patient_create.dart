import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/patient_create_controller.dart';
import 'package:getx_b_dental/pages/widgets/form_page.dart';

class PatientCreate extends StatelessWidget {
  PatientCreate({super.key}) {
    controller = Get.put(PatientCreateController(), tag: tag);
  }

  // Each open page needs its own controller.
  final String tag = UniqueKey().toString();
  late final PatientCreateController controller;

  Widget _watch(String id, Widget Function(PatientCreateController) builder) =>
      GetBuilder<PatientCreateController>(tag: tag, id: id, builder: builder);

  @override
  Widget build(BuildContext context) {
    return _watch(
      'loading_title',
      (controller) => FormPage(
        title:
            controller.patientId != null ? "Update patient" : "Create patient",
        isLoading: controller.isLoading,
        onSave: controller.createOrUpdatePatient,
        children: [
          TextField(
            controller: controller.nameTextCont,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: "Name"),
          ),
          TextField(
            controller: controller.phoneTextCont,
            keyboardType: TextInputType.phone,
            enabled: controller.isPhoneEditable,
            decoration: InputDecoration(
              labelText: "Phone",
              helperText: controller.isPhoneEditable
                  ? null
                  : "The phone number can't be changed.",
            ),
          ),
          _watch(
            'birthdate',
            (controller) => DateField(
              label: 'Birthdate',
              date: controller.selectedBirthdate,
              onPicked: controller.setBirthdate,
            ),
          ),
          _watch(
            'sex',
            (controller) => SegmentedButton<String>(
              emptySelectionAllowed: true,
              segments: const [
                ButtonSegment(
                    value: "Male", label: Text("Male"), icon: Icon(Icons.man)),
                ButtonSegment(
                    value: "Female",
                    label: Text("Female"),
                    icon: Icon(Icons.woman)),
              ],
              selected: {
                if (controller.selectedSex != null) controller.selectedSex!
              },
              // Tapping the chosen side again keeps it chosen.
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) controller.setSex(selection.first);
              },
            ),
          ),
        ],
      ),
    );
  }
}
