import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();
  User? user;
  String? error;
  bool isLoading = false;

  AuthViewModel() {
    user = FirebaseAuth.instance.currentUser;
    listenToAuthState();
  }

  void listenToAuthState() {
    _repo.authStateChanges.listen((u) {
      user = u;
      notifyListeners();
    });
  }

  Future<bool> signUp(String email, String password) async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();

      user = await _repo.signUp(email, password);

      isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      error = e.message ?? "Sign up failed";
      notifyListeners();
      return false;
    } catch (e) {
      isLoading = false;
      error = "Something went wrong. Please try again.";
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();

      user = await _repo.login(email, password);

      isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      error = e.message ?? "Login failed";
      notifyListeners();
      return false;
    } catch (e) {
      isLoading = false;
      error = "Something went wrong. Please try again.";
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _repo.logout();
  }
}
