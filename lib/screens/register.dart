import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  final TextEditingController nameController =
  TextEditingController();

  final TextEditingController genderController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  final TextEditingController confirmPasswordController =
  TextEditingController();

  bool validatePassword(String password) {

    RegExp passwordRegex = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$',
    );

    return passwordRegex.hasMatch(password);
  }

  void showMsg(String msg, Color color) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
      ),
    );
  }

  Future<void> registerUser() async {

    String name = nameController.text.trim();

    String gender = genderController.text.trim();

    String password = passwordController.text.trim();

    String confirmPassword =
    confirmPasswordController.text.trim();

    if (name.isEmpty ||
        gender.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {

      showMsg("All fields are required", Colors.red);
      return;
    }

    if (!validatePassword(password)) {

      showMsg(
        "Password must contain uppercase, lowercase, digit & special character",
        Colors.red,
      );

      return;
    }

    if (password != confirmPassword) {

      showMsg("Passwords do not match", Colors.red);
      return;
    }

    SharedPreferences prefs =
    await SharedPreferences.getInstance();

    await prefs.setString('username', name);
    await prefs.setString('password', password);

    showMsg("Registration Successful", Colors.green);

    Future.delayed(
      const Duration(milliseconds: 800),
          () {
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.orange,

      appBar: AppBar(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        title: const Text("Register"),
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: SingleChildScrollView(
            child: Column(
              children: [

                const Text(
                  "CREATE ACCOUNT",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 30),

                TextField(
                  controller: nameController,

                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,

                    hintText: "Name",

                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: genderController,

                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,

                    hintText: "Gender",

                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: passwordController,
                  obscureText: true,

                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,

                    hintText: "Password",

                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: confirmPasswordController,
                  obscureText: true,

                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,

                    hintText: "Confirm Password",

                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                ElevatedButton(

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.orange,

                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 50,
                      vertical: 12,
                    ),
                  ),

                  onPressed: registerUser,

                  child: const Text("REGISTER"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}