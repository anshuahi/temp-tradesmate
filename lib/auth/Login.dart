import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tradesmate_flutter/api-integration/get-all-calls.dart';
import 'package:tradesmate_flutter/api-integration/get-customer-details.dart';
import 'package:tradesmate_flutter/api-integration/get-jobs.dart';
import 'package:tradesmate_flutter/api-integration/login-api.dart';
import '../components/HomePage.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

void saveUserData(Map<String, dynamic> data) {
  UserService().setUserData(data);
  String agentId = data["agent_id"] ?? "";
  print("agentId $agentId");
  if (agentId != "") {
    getAllJobs(agentId);
    getAllCustomers(agentId);
    getAllCalls(agentId);
    print("call agent ID, api calls ${UserService().agentId}");
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isChecked = false;
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> _handleLogin() async {
    setState(() {
      isLoading = true; // Show loader
    });
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();
    print("$username :: $password");
    if (username.isNotEmpty && password.isNotEmpty) {
      final response = await login(username, password);
      //     jsonDecode(
      //   "{\"login\":true,\"message\":\"Login successful!\",\"token\":\"34567\",\"userData\":{\"agent_id\":\"agent_2d4e9868d2fe3573458a742012\",\"name\":\"David\",\"phone\":\"+12832929329\",\"credit\":0,\"email\":\"david@gmail.com\"}}",
      // );
      // saveUserData(response['userData']);
      // Navigator.pushReplacement(
      //   context,
      //   MaterialPageRoute(builder: (context) => MainScreen()),
      // );
      // setState(() {
      //   isLoading = false; // Show loader
      // });
      // return;
      if (response != null) {
        if (response['login'] == true) {
          // print(response['userData']);
          saveUserData(response['userData']);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => MainScreen()),
          );
          // print('Login successful: $response');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid credentials'),
              backgroundColor: Colors.red,
            ),
          );
        }
        // Handle success (e.g., store token, navigate to another screen)
      } else {
        // Handle failure
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid credentials'),
            backgroundColor: Colors.red,
          ),
        );
        // print('Invalid credentials');
      }
    } else {
      setState(() {
        isLoading = true; // Show loader
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter username and password'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6A81F4), Color(0xFFA7B4FC)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // TRADEMATE at Upper-Left
          Positioned(
            top: 50,
            left: 20,
            child: Text(
              "TRADESMATE",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: "Poppins",
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
          ),
          Center(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      "LOGIN",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6A81F4),
                        fontFamily: "Poppins",
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  TextField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      hintText: "Username",
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(14),
                        child: SvgPicture.asset('assets/images/user.svg'),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: "Password",
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(14),
                        child: SvgPicture.asset('assets/images/password.svg'),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: isChecked,
                            onChanged: (value) {
                              setState(() {
                                isChecked = value!;
                              });
                            },
                            activeColor: const Color(0xFF6A81F4),
                          ),
                          const Text("Remember Me"),
                        ],
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          "Forgot Password?",
                          style: TextStyle(color: Color(0xFF6A81F4)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 45,
                      child:
                          isLoading
                              ? Center(
                                child: SizedBox(
                                  width: 40, // Equal width & height
                                  height: 40,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 4,
                                  ),
                                ),
                              )
                              : ElevatedButton(
                                onPressed: _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6A81F4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  elevation: 5,
                                ),
                                child: const Text(
                                  "Login",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
