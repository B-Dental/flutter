import 'package:get/get.dart';
import 'package:getx_b_dental/utils/refresh_bus.dart';
import 'package:getx_b_dental/utils/session.dart';
import 'package:getx_b_dental/main.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class VisitController extends GetxController {
  var jwt = '';
  var loaded = false;
  String? error;
  var visits = <Map<String, dynamic>>[];

  @override
  void onInit() {
    super.onInit();
    RefreshBus.add(this, getInfo);
    getInfo();
  }

  @override
  void onClose() {
    RefreshBus.remove(this);
    super.onClose();
  }

  /// Keeps a loaded list on screen; the page offers Retry when there is none.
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
      Get.offAllNamed("/"); // Navigate to login if JWT is missing
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('$url/visits/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $jwt',
        },
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        visits.assignAll(List<Map<String, dynamic>>.from(res));
        loaded = true;
        error = null;
        update();
      } else if (response.statusCode == 401) {
        expireSession();
      } else {
        final res = jsonDecode(response.body);
        _fail(res['error'] ?? 'Something went wrong.');
      }
    } catch (e) {
      _fail('Network error. Please try again later.');
    }
  }

  Future<void> logOut() async {
    sharedPreferences!.remove('jwt');
    Get.offAllNamed("/");
  }
}
