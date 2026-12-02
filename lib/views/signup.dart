import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';

TextEditingController emailController = TextEditingController();
TextEditingController passwordController = TextEditingController();
TextEditingController nameController = TextEditingController();

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(("Create Account")),
        backgroundColor: AppColors.primary,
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
              "Enter your name",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w200,
                color: AppColors.secondary,
              ),
            ),
            SizedBox(height: 25),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                hintText: "Your Name",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
                suffixIcon: Icon(Icons.visibility_sharp),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "Enter your email or phone number",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w200,
                color: AppColors.secondary,
              ),
            ),
            SizedBox(height: 25),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                hintText: "Your Email or Phone Number",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
                suffixIcon: Icon(Icons.visibility_sharp),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "Enter your password",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w200,
                color: AppColors.secondary,
              ),
            ),
            SizedBox(height: 25),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(
                hintText: "Your secret code",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
                suffixIcon: Icon(Icons.visibility_off),
              ),
            ),
            SizedBox(height: 25),
            MaterialButton(
              onPressed: () {
                print(
                  "The Name is ${nameController.text}  and the email is ${emailController.text} and the password is ${passwordController.text}",
                );
                if (nameController.text.isEmpty ||
                    emailController.text.isEmpty ||
                    passwordController.text.isEmpty) {
                  Get.snackbar(
                    "Error",
                    "Please enter both name , email and password",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.secondary,
                    colorText: Colors.white,
                  );
                  return;
                } else {
                  Get.snackbar(
                    "Create Account",
                    "The Name is ${nameController.text}  and the email is ${emailController.text} and the password is ${passwordController.text}",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.secondary,
                    colorText: Colors.white,
                  );
                  return;
                }
              },
              color: AppColors.primary,
              height: 50,
              minWidth: double.infinity,
              child: Text(
                "Create Account",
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
                  "Already have an account?",
                  style: TextStyle(color: Colors.pink),
                ),
                SizedBox(width: 10),
                Text("Sign In", style: TextStyle(color: Colors.pink)),
                Spacer(),
                SizedBox(width: 10),
                Text(
                  "Forgot Password?",
                  style: TextStyle(
                    color: const Color.fromARGB(255, 174, 52, 43),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
