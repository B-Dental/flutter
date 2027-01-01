import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/payment_conrtoller.dart';
import 'package:getx_b_dental/pages/cards/payment_card.dart';
import 'package:getx_b_dental/pages/widgets/record_list.dart';

class Payment extends StatelessWidget {
  Payment({super.key});

  final PaymentController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Payments'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed("/payment/create"),
        icon: const Icon(Icons.add),
        label: const Text('Add payment'),
      ),
      body: GetBuilder<PaymentController>(
        builder: (controller) => RecordList(
          loaded: controller.loaded,
          error: controller.error,
          onRefresh: controller.getInfo,
          emptyIcon: Icons.payments_outlined,
          emptyMessage: 'No payments yet. Add your first one.',
          itemCount: controller.payments.length,
          itemBuilder: (context, i) {
            final item = controller.payments[i];
            return PaymentCard(
                item['id'],
                item['patient']['name'],
                item['Doctor']['name'],
                double.parse(item['amount'].toString()),
                DateTime.parse(item['date']));
          },
        ),
      ),
    );
  }
}
