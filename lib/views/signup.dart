import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:flutter_application_1/configs/api_config.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:flutter_application_1/controllers/orderscontroller.dart';
import 'package:flutter_application_1/controllers/profilecontroller.dart';
import 'package:flutter_application_1/widgets/auth_widgets.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

TextEditingController emailController = TextEditingController();
TextEditingController passwordController = TextEditingController();
TextEditingController nameController = TextEditingController();

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  Future<void> _handleSignUp() async {
                if (nameController.text.trim().isEmpty ||
                    emailController.text.trim().isEmpty ||
                    passwordController.text.isEmpty) {
                  Get.snackbar(
                    "Error",
                    "Please enter name, email and password",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.primary,
                    colorText: Colors.white,
                  );
                  return;
                }
                try {
                  final response = await http.post(
                    Uri.parse(ApiConfig.url("register.php")),
                    headers: {"Content-Type": "application/json"},
                    body: jsonEncode({
                      "name": nameController.text.trim(),
                      "email": emailController.text.trim(),
                      "password": passwordController.text,
                    }),
                  );
                  final data = jsonDecode(response.body);
                  final ok = data["status"] == "success";
                  Get.snackbar(
                    ok ? "Welcome!" : "Sign up failed",
                    data["message"] ?? "",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: ok ? AppColors.success : AppColors.primary,
                    colorText: Colors.white,
                  );
                  if (ok) {
                    // Sign the new user in and go straight to the dashboard.
                    final login = Get.find<Logincontroller>();
                    login.saveUsername(emailController.text.trim());
                    login.saveUserId(
                      int.tryParse(data["user_id"].toString()) ?? 0,
                    );
                    Get.find<ProfileController>().clear();
                    Get.find<ProfileController>().name.value =
                        nameController.text.trim();
                    Get.find<OrdersController>().fetch();
                    Get.find<ProfileController>().fetch();
                    Get.offAllNamed('/home');
                  }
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
    return AuthScaffold(
      title: 'Create account',
      subtitle: 'Join Sizzle and get food delivered fast',
      onBack: () => Get.back(),
      children: [
        AuthField(
          controller: nameController,
          label: 'Name',
          hint: 'Your name',
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 18),
        AuthField(
          controller: emailController,
          label: 'Email or phone number',
          hint: 'Your email or phone number',
          icon: Icons.mail_outline,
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
        const SizedBox(height: 28),
        AuthButton(text: 'Create Account', onPressed: _handleSignUp),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Already have an account? ',
              style: TextStyle(color: AppColors.textGrey, fontSize: 13),
            ),
            GestureDetector(
              onTap: () => Get.back(),
              child: const Text(
                'Sign In',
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
