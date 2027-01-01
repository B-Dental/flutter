import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/main.dart';

class UrlInputDialog extends StatelessWidget {
  final TextEditingController urlController = TextEditingController(text: url);

  UrlInputDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: urlController,
          decoration: const InputDecoration(
            labelText: "Server address",
          ),
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: () {
                Get.back(); // Close the dialog
              },
              child: const Text("Cancel"),
            ),
            FilledButton(
              onPressed: () {
                String enteredUrl = urlController.text.trim();
                if (enteredUrl.isNotEmpty) {
                  url = enteredUrl;
                  sharedPreferences!.setString('url', enteredUrl);
                  Get.back();
                }
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ],
    );
  }
}
