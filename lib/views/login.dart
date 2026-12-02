import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

TextEditingController usernameController = TextEditingController();
TextEditingController passwordController = TextEditingController();
Logincontroller loginController = Get.put(Logincontroller());

// Change to 10.0.2.2 for Android emulator, localhost for desktop/iOS sim,
// or your PC's LAN IP for a physical device.
const String apiBaseUrl = "http://localhost/SIZZLE_api";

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
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("$apiBaseUrl/login.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      // If PHP crashed (like the missing-table fatal you hit earlier),
      // it returns HTML, not JSON — catch that here instead of throwing.
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["status"] == "success") {
        loginController.saveUsername(email);
        Get.offAllNamed('/home');
      } else {
        Get.snackbar(
          "Login Failed",
          data["message"] ?? "Invalid credentials",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } on FormatException {
      // Happens when the server returns HTML (fatal error / 404)
      Get.snackbar(
        "Server Error",
        "The server did not return valid JSON. Check your PHP logs.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Connection Error",
        "Could not reach the server: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    usernameController.text = loginController.readUsername();
    return Scaffold(
      appBar: AppBar(
        title: Text("Snoopy"),
        backgroundColor: AppColors.background,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/snoop.png.jpg", width: 500, height: 200),
              ],
            ),
            SizedBox(height: 25),

            Text(
              "Enter your username",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w200,
                color: const Color.fromARGB(255, 100, 8, 8),
              ),
            ),
            SizedBox(height: 25),
            TextField(
              controller: usernameController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: "Your Email or Phone Number",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "Enter your password",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w200,
                color: const Color.fromARGB(255, 102, 11, 11),
              ),
            ),
            SizedBox(height: 25),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: "Your secret code",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            SizedBox(height: 25),
            MaterialButton(
              onPressed: _handleLogin,
              color: const Color.fromARGB(255, 174, 52, 43),
              height: 50,
              minWidth: double.infinity,
              child: Text(
                "Login",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w200,
                  color: Colors.white,
                ),
              ),
            ),
            Row(
              children: [
                Text(
                  "No Account?",
                  style: TextStyle(color: AppColors.secondary),
                ),
                SizedBox(width: 10),
                GestureDetector(
                  onTap: () => Get.toNamed('/signup'),
                  child: Text(
                    "Register",
                    style: TextStyle(color: AppColors.secondary),
                  ),
                ),
                Spacer(),
                Text(
                  "Forgot Password?",
                  style: TextStyle(color: AppColors.secondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
