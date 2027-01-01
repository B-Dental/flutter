import 'package:get/get.dart';
import 'package:getx_b_dental/utils/refresh_bus.dart';
import 'package:getx_b_dental/utils/session.dart';
import 'package:getx_b_dental/main.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PaymentDetailsController extends GetxController {
  var jwt = '';
  var id = 0;
  var loaded = false;
  String? error;
  var amount = '';
  var date = '             ';
  var doctorName = '';
  var patientId = 0;
  var patientName = '';
  var patientSex = '';
  var patientPhone = '';

  @override
  void onInit() {
    super.onInit();
    final paymentId = Get.arguments as int?;
    if (paymentId != null) {
      id = paymentId;
      RefreshBus.add(this, getInfo, record: 'payment/$id');
      getInfo();
    }
  }

  @override
  void onClose() {
    RefreshBus.remove(this);
    super.onClose();
  }

  /// Keeps loaded data on screen; the page offers Retry when there is none.
  void _fail(String message) {
    if (loaded) {
      Get.snackbar('Error', message);
      return;
    }
    error = message;
    update();
  }

  Future<void> getInfo() async {
    jwt = sharedPreferences!.getString('jwt') ?? '';
    if (jwt.isEmpty) {
      Get.offAllNamed("/");
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('$url/payments/profile/$id'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $jwt'
        },
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        amount = res['amount'].toString().split('.')[0]; // Remove decimals
        date = res['date'];
        doctorName = res['doctor_name'];
        patientId = res['patient_id'];
        patientName = res['patient_name'];
        patientSex = res['patient_sex'];
        patientPhone = res['patient_phone'];
        loaded = true;
        error = null;
        update();
      } else if (response.statusCode == 401) {
        expireSession();
      } else {
        final res = jsonDecode(response.body);
        _fail(res['error'] ?? 'Could not load this record.');
      }
    } catch (e) {
      _fail('Network error. Please try again later.');
    }
  }

  Future<void> logOut() async {
    sharedPreferences!.remove("login");
    Get.offAllNamed("/");
  }
}
