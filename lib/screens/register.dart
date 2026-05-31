import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController genderController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
  TextEditingController();

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  String? nameError;
  String? genderError;
  String? passwordError;
  String? confirmPasswordError;

  @override
  void initState() {
    super.initState();

    // ✅ FIX: Clear password error while typing
    passwordController.addListener(() {
      if (passwordError != null) {
        setState(() {
          passwordError = null;
        });
      }
    });

    // ✅ FIX: Clear confirm password error while typing
    confirmPasswordController.addListener(() {
      if (confirmPasswordError != null) {
        setState(() {
          confirmPasswordError = null;
        });
      }
    });
  }

  bool validatePassword(String password) {
    RegExp passwordRegex = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$',
    );
    return passwordRegex.hasMatch(password);
  }

  Future<void> registerUser() async {
    setState(() {
      nameError = null;
      genderError = null;
      passwordError = null;
      confirmPasswordError = null;
    });

    String name = nameController.text.trim();
    String gender = genderController.text.trim();
    String password = passwordController.text.trim();
    String confirmPassword = confirmPasswordController.text.trim();

    bool hasError = false;

    if (name.isEmpty) {
      nameError = "Name is required";
      hasError = true;
    }

    if (gender.isEmpty) {
      genderError = "Gender is required";
      hasError = true;
    }

    if (password.isEmpty) {
      passwordError = "Password is required";
      hasError = true;
    } else if (!validatePassword(password)) {
      passwordError =
      "Must contain uppercase, lowercase, number & special character";
      hasError = true;
    }

    if (confirmPassword.isEmpty) {
      confirmPasswordError = "Confirm password is required";
      hasError = true;
    } else if (password != confirmPassword) {
      confirmPasswordError = "Passwords do not match";
      hasError = true;
    }

    setState(() {});

    if (hasError) return;

    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString('username', name);
    await prefs.setString('gender', gender);
    await prefs.setString('password', password);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Registration Successful"),
        backgroundColor: Colors.green,
      ),
    );

    Future.delayed(const Duration(milliseconds: 800), () {
      Navigator.pop(context);
    });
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

                // NAME
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Name",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                if (nameError != null)
                  Text(nameError!,
                      style: const TextStyle(color: Colors.red)),

                const SizedBox(height: 15),

                // GENDER
                DropdownButtonFormField<String>(
                  value: genderController.text.isEmpty
                      ? null
                      : genderController.text,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Select Gender",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: "Male", child: Text("Male")),
                    DropdownMenuItem(value: "Female", child: Text("Female")),
                    DropdownMenuItem(
                        value: "Prefer not to say",
                        child: Text("Prefer not to say")),
                    DropdownMenuItem(value: "Other", child: Text("Other")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      genderController.text = value!;
                      genderError = null; // ✅ FIX
                    });
                  },
                ),
                if (genderError != null)
                  Text(genderError!,
                      style: const TextStyle(color: Colors.red)),

                const SizedBox(height: 15),

                // PASSWORD
                TextField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Password",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                    ),
                  ),
                ),
                if (passwordError != null)
                  Text(passwordError!,
                      style: const TextStyle(color: Colors.red)),

                const SizedBox(height: 15),

                // CONFIRM PASSWORD
                TextField(
                  controller: confirmPasswordController,
                  obscureText: !isConfirmPasswordVisible,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Confirm Password",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isConfirmPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          isConfirmPasswordVisible =
                          !isConfirmPasswordVisible;
                        });
                      },
                    ),
                  ),
                ),
                if (confirmPasswordError != null)
                  Text(confirmPasswordError!,
                      style: const TextStyle(color: Colors.red)),

                const SizedBox(height: 25),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(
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