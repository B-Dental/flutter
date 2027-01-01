import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/pages/widgets/record_tile.dart';
import 'package:getx_b_dental/utils/amount.dart';

class VisitCard extends StatelessWidget {
  final int id;
  final String name;
  final double charge;
  final DateTime date;

  const VisitCard(this.id, this.name, this.charge, this.date, {super.key});

  @override
  Widget build(BuildContext context) {
    return RecordTile(
      icon: Icons.medical_services_outlined,
      title: name,
      subtitle: date.toString().substring(0, 10),
      trailing: formatAmount(charge),
      onTap: () => Get.toNamed("/visit/details", arguments: id),
    );
  }
}
