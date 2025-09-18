import 'package:collaborative_to_do/config/app_theme.dart';
import 'package:collaborative_to_do/config/util.dart';
import 'package:collaborative_to_do/widgets/custom_snckbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import '../config/app_routes.dart';
import 'package:resize/resize.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _obscurePassword = true;

  void _handleLogin(AuthViewModel authVM) async {
    hideKeyboard(context);
    if (_formKey.currentState?.validate() ?? false) {
      try {
        final success = await authVM.login(
          emailController.text.trim(),
          passwordController.text.trim(),
        );

        if (success && mounted) {
          showCustomSnackBar(context, "Login successful!", isError: false);
          Navigator.pushReplacementNamed(context, AppRoutes.home);
        } else if (authVM.error != null) {
          showCustomSnackBar(context, authVM.error!, isError: true);
        }
      } catch (e) {
        showCustomSnackBar(
          context,
          "Unexpected error occurred. Please try again.",
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 50.h),
              CircleAvatar(
                radius: 50.w,
                backgroundColor: Colors.transparent,
                backgroundImage: AssetImage(iconImage),
              ),
              SizedBox(height: 20.h),
              Text(
                "Login",
                style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 40.h),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    CustomTextField(
                      controller: emailController,
                      hintText: "Email",
                      keyboardType: TextInputType.emailAddress,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[a-zA-Z0-9@._%+-]'),
                        ),
                      ],
                      validator: (val) {
                        if (val == null || val.isEmpty) return "Email required";
                        final emailRegex = RegExp(
                          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                        );
                        if (!emailRegex.hasMatch(val))
                          return "Enter a valid email";
                        return null;
                      },
                    ),
                    SizedBox(height: 16.h),

                    CustomTextField(
                      controller: passwordController,
                      hintText: "Password",
                      isPassword: _obscurePassword,

                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          size: 24.sp,
                        ),
                        onPressed: () => setState(() {
                          _obscurePassword = !_obscurePassword;
                        }),
                      ),

                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      ],
                      validator: (val) {
                        if (val == null || val.isEmpty)
                          return "Password required";
                        if (val.length < 8) return "Minimum 8 characters";
                        return null;
                      },
                    ),
                    SizedBox(height: 30.h),

                    CustomButton(
                      text: authVM.isLoading ? "Logging in..." : "Login",
                      onPressed: authVM.isLoading
                          ? null
                          : () => _handleLogin(authVM),
                    ),
                    SizedBox(height: 16.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.signup,
                            );
                          },
                          child: Text(
                            "Sign Up",
                            style: TextStyle(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
