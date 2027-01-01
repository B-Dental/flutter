import 'package:get/get.dart';
import 'package:getx_b_dental/utils/refresh_bus.dart';
import 'package:getx_b_dental/utils/session.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../main.dart';

class PatientDetailsController extends GetxController {
  var jwt = '';
  var id = 0;
  var loaded = false;
  String? error;
  var name = '';
  var phone = '';
  var sex = '';
  var dues = '';
  var birthdate = '';
  var visits = <Map<String, dynamic>>[];
  var payments = <Map<String, dynamic>>[];

  @override
  void onInit() {
    super.onInit();
    final patientId = Get.arguments as int?;
    if (patientId != null) {
      id = patientId;
      RefreshBus.add(this, getInfo, record: 'patient/$id');
      getInfo();
    } else {
      Get.back();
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
        Uri.parse('$url/patients/profile/$id'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $jwt',
        },
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        name = res['name'];
        phone = res['phone'];
        sex = res['sex'];
        dues = res['dues'].toString().split('.')[0]; // Remove decimal
        birthdate = (DateTime.parse(res['birth']).toString().split(' ')[0]);
        visits.assignAll(List<Map<String, dynamic>>.from(res['visits']));
        payments.assignAll(List<Map<String, dynamic>>.from(res['payments']));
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
