import 'package:get/get.dart';
import 'package:getx_b_dental/utils/refresh_bus.dart';
import 'package:getx_b_dental/utils/session.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../main.dart';

class DoctorController extends GetxController {
  String name = '';
  String phone = '';
  String dues = '';
  var loaded = false;
  String? error;
  List<Map<String, dynamic>> visits = [];

  @override
  void onInit() {
    super.onInit();
    RefreshBus.add(this, getUserInfo);
    getUserInfo();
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

  Future<void> getUserInfo() async {
    String jwt = sharedPreferences!.getString('jwt') ?? '';

    if (jwt.isEmpty) {
      Get.offAllNamed("/"); // Navigate to login if JWT is missing
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('$url/doctors/profile'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $jwt'
        },
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        name = res['name'];
        phone = res['phone'];
        dues = res['dues'].toString().split(".")[0];
        visits = List<Map<String, dynamic>>.from(res['visits']);
        loaded = true;
        error = null;
        update(); // Add this to trigger UI update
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
