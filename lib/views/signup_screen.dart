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

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  void _handleSignUp(AuthViewModel authVM) async {
    if (_formKey.currentState?.validate() ?? false) {
      try {
        final success = await authVM.signUp(
          emailController.text.trim(),
          passwordController.text.trim(),
        );

        if (success && mounted) {
          showCustomSnackBar(
            context,
            "Account created successfully!",
            isError: false,
          );
          Navigator.pushReplacementNamed(context, AppRoutes.login);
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
              SizedBox(height: 30.h),
              CircleAvatar(
                radius: 50.w,
                backgroundColor: Colors.transparent,
                backgroundImage: AssetImage(iconImage),
              ),

              SizedBox(height: 20.h),
              Text(
                "Create Account",
                style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 30.h),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    CustomTextField(
                      controller: emailController,
                      hintText: "Email",
                      keyboardType: TextInputType.emailAddress,
                      maxLines: 1,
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
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      ],
                      validator: (pwd) {
                        if (pwd == null || pwd.isEmpty) {
                          return "Password required";
                        }
                        if (pwd.length < 8) return "Minimum 8 characters";
                        if (!RegExp(r'[0-9]').hasMatch(pwd)) {
                          return "Include at least one number";
                        }
                        if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(pwd)) {
                          return "Include at least one special character";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16.h),

                    CustomTextField(
                      controller: confirmPasswordController,
                      hintText: "Confirm Password",
                      isPassword: _obscureConfirmPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          size: 24.sp,
                        ),
                        onPressed: () => setState(
                          () => _obscureConfirmPassword =
                              !_obscureConfirmPassword,
                        ),
                      ),
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Confirm password required";
                        }
                        if (value.length < 8) return "Minimum 8 characters";
                        if (!RegExp(r'[0-9]').hasMatch(value)) {
                          return "Include at least one number";
                        }
                        if (!RegExp(
                          r'[!@#$%^&*(),.?":{}|<>]',
                        ).hasMatch(value)) {
                          return "Include at least one special character";
                        }
                        if (value != passwordController.text) {
                          return "Passwords do not match";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 30.h),

                    CustomButton(
                      text: authVM.isLoading ? "Signing Up..." : "Sign Up",
                      onPressed: authVM.isLoading
                          ? null
                          : () {
                              hideKeyboard(context);
                              _handleSignUp(authVM);
                            },
                    ),

                    SizedBox(height: 16.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Already have an account? ",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.login,
                            );
                          },
                          child: Text(
                            "Login",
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
