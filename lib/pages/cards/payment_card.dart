import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/pages/widgets/record_tile.dart';
import 'package:getx_b_dental/utils/amount.dart';

class PaymentCard extends StatelessWidget {
  final int id;
  final String patientName;
  final String doctorName;
  final double amount;
  final DateTime date;

  /// Off on a patient's own page, where the name would repeat on every row.
  final bool showPatient;

  const PaymentCard(
      this.id, this.patientName, this.doctorName, this.amount, this.date,
      {super.key, this.showPatient = true});

  @override
  Widget build(BuildContext context) {
    final day = date.toString().substring(0, 10);

    return RecordTile(
      icon: Icons.payments_outlined,
      title: showPatient ? patientName : 'Dr. $doctorName',
      subtitle: showPatient ? '$day · Dr. $doctorName' : day,
      trailing: formatAmount(amount),
      onTap: () => Get.toNamed("/payment/details", arguments: id),
    );
  }
}
