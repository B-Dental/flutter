import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/auth_controller.dart';
import 'package:getx_b_dental/pages/cards/url_input_dialog.dart';
import 'package:getx_b_dental/utils/configured_url.dart';

class Login extends StatelessWidget {
  Login({super.key});

  final AuthController controller = Get.put(AuthController());
  final FocusNode passwordFocus = FocusNode();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          // A server set through BACKEND_URL cannot be changed here.
          if (configuredUrl == null)
            IconButton(
              tooltip: 'Server address',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Get.defaultDialog(
                title: "Server address",
                contentPadding: const EdgeInsets.all(16),
                content: UrlInputDialog(),
              ),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    // The logo is dark blue, so it needs a light background.
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        color: Colors.white,
                        width: 96,
                        height: 96,
                        child: Image.asset('assets/logo_nobg.png',
                            fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text("B-Dental",
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 32),
                  TextField(
                    keyboardType: TextInputType.phone,
                    controller: controller.phoneTextCont,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: "Phone",
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    onSubmitted: (_) => passwordFocus.requestFocus(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller.passwordTextCont,
                    focusNode: passwordFocus,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: "Password",
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    onSubmitted: (_) => controller.login(),
                  ),
                  const SizedBox(height: 24),
                  GetBuilder<AuthController>(
                    builder: (controller) => FilledButton(
                      onPressed: controller.isLoading ? null : controller.login,
                      child: controller.isLoading
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text("Login"),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Get.snackbar(
                      'New Doctor?!!',
                      'Call me 0994669593',
                    ),
                    child: const Text("Need an account?"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
