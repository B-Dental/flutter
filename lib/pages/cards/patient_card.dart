import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/pages/widgets/record_tile.dart';

class PatientCard extends StatelessWidget {
  final int id;
  final String name;
  final String phone;
  final int sex;

  const PatientCard(this.id, this.name, this.phone, this.sex, {super.key});

  @override
  Widget build(BuildContext context) {
    return RecordTile(
      icon: sex == 1 ? Icons.man : Icons.woman,
      title: name,
      subtitle: phone,
      onTap: () => Get.toNamed("/patient/details", arguments: id),
    );
  }
}
