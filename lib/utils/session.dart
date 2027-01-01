import 'package:get/get.dart';
import 'package:getx_b_dental/main.dart';

/// Signs the user out after the server rejects the token.
/// Several requests can fail together, so only the first one acts.
void expireSession() {
  if (sharedPreferences!.getString('jwt') == null) return;
  sharedPreferences!.remove('jwt');
  Get.offAllNamed('/');
  Get.snackbar('Session expired', 'Please log in again.');
}
