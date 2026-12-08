import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/api_config.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:flutter_application_1/controllers/orderscontroller.dart';
import 'package:flutter_application_1/controllers/profilecontroller.dart';
import 'package:flutter_application_1/widgets/auth_widgets.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

TextEditingController usernameController = TextEditingController();
TextEditingController passwordController = TextEditingController();
Logincontroller loginController = Get.put(Logincontroller());


class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  Future<void> _handleLogin() async {
    final email = usernameController.text.trim();
    final password = passwordController.text;

    // Basic validation first — no point hitting the API with empty fields
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter both username and password",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primary,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.url("login.php")),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      // If PHP crashed (like the missing-table fatal you hit earlier),
      // it returns HTML, not JSON — catch that here instead of throwing.
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["status"] == "success") {
        loginController.saveUsername(email);
        loginController.saveUserId(
          int.tryParse(data["user_id"].toString()) ?? 0,
        );
        Get.find<ProfileController>().clear();
        Get.find<OrdersController>().fetch();
        Get.find<ProfileController>().fetch();
        Get.offAllNamed('/home');
      } else {
        Get.snackbar(
          "Login Failed",
          data["message"] ?? "Invalid credentials",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.primary,
          colorText: Colors.white,
        );
      }
    } on FormatException {
      // Happens when the server returns HTML (fatal error / 404)
      Get.snackbar(
        "Server Error",
        "The server did not return valid JSON. Check your PHP logs.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primary,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Connection Error",
        "Could not reach the server: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primary,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    usernameController.text = loginController.readUsername();
    return AuthScaffold(
      title: 'Welcome back',
      subtitle: 'Log in to order your favourite food',
      children: [
        AuthField(
          controller: usernameController,
          label: 'Email or phone number',
          hint: 'Your email or phone number',
          icon: Icons.person_outline,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),
        AuthField(
          controller: passwordController,
          label: 'Password',
          hint: 'Your secret code',
          icon: Icons.lock_outline,
          isPassword: true,
        ),
        const SizedBox(height: 10),
        const Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Forgot password?',
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 24),
        AuthButton(text: 'Login', onPressed: _handleLogin),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Don't have an account? ",
              style: TextStyle(color: AppColors.textGrey, fontSize: 13),
            ),
            GestureDetector(
              onTap: () => Get.toNamed('/signup'),
              child: const Text(
                'Register',
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
