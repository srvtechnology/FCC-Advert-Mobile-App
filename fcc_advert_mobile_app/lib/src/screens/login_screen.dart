import 'package:fcc_advert_mobile_app/src/components/button.dart';
import 'package:fcc_advert_mobile_app/src/components/login_heading.dart';
import 'package:fcc_advert_mobile_app/src/config/colors.dart';
import 'package:fcc_advert_mobile_app/src/screens/otp_screen.dart';
import 'package:fcc_advert_mobile_app/src/utils/Constants.dart';
import 'package:flutter/material.dart';

import '../services/login_service.dart';

class LoginScreen extends StatefulWidget {
  static String routename = "/login";
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();

}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); // 2 tabs: User, Vendor
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ✅ Reusable login form widget
  Widget buildLoginForm(String type) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    final FocusNode emailFocus = FocusNode();
    final FocusNode passwordFocus = FocusNode();
    final loginService = LoginService();
    bool isLoading = false;
    return StatefulBuilder(
      builder: (context, setInnerState) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("$type Email",
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 5),
            TextField(
              controller: emailController,
              focusNode: emailFocus,
              decoration: InputDecoration(
                hintText: "Enter your email",
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 15),
            Text("$type Password",
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 5),
            TextField(
              controller: passwordController,
              focusNode: passwordFocus,
              obscureText: true,
              decoration: InputDecoration(
                hintText: "Enter your password",
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 20),
            customButton(
              text: "Login as $type",
              onPressed: () async {
                setInnerState(() => isLoading = true);
                if (emailController.text.isEmpty ||
                    passwordController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Fields cannot be empty"),
                        backgroundColor: Colors.red),
                  );
                } else {
                  var response = await loginService.login(
                      emailController.text, passwordController.text);
                  if (response["status"] == 200 ||
                      response["status"] == 201) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                          Text("OTP Sent Successfully, Please Check Email!"),
                          backgroundColor: Colors.green),
                    );
                    Navigator.pushNamed(context, OTPScreen.routename,
                        arguments: {'email': emailController.text});
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text("Login Failed: ${response["message"]}"),
                          backgroundColor: Colors.red),
                    );
                  }
                }
                setInnerState(() => isLoading = false);
              },
              child: isLoading
                  ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : null,
            ),
          ],
        );
      },
    );
  }

  Widget buildCenteredForm(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text("Login"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blue,
          tabs: const [
            Tab(text: "Enumerators Login"),
            Tab(text: "Cashier  Login"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          buildCenteredForm(buildLoginForm("Enumerators")),
          buildCenteredForm(buildLoginForm("Cashier")),
        ],
      ),
    );
  }
}