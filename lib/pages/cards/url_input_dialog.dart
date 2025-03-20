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
            hintText: "Enter URL",
            border: OutlineInputBorder(),
          ),
          
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            TextButton(
              onPressed: () {
                Get.back(); // Close the dialog
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                String enteredUrl = urlController.text.trim();
                if (enteredUrl.isNotEmpty) {
                  url = enteredUrl;
                  Get.back();
                }
              },
              child: const Text("Submit"),
            ),
          ],
        ),
      ],
    );
  }
}
