import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../app_url.dart';
import 'package:http/http.dart' as http;

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _token != null;

  // Load user data from SharedPreferences
  Future<void> loadUserData() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    final userData = prefs.getString('user_model');

    if (token != null && userData != null) {
      _token = token;
      _user = UserModel.fromJson(jsonDecode(userData));
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await http.post(
        Uri.parse(AppUrl.login),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['data'] != null) {
        _token = data['token'];
        _user = UserModel.fromJson(data['data']);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', _token!);
        await prefs.setString('user_model', jsonEncode(_user!.toJson()));

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = data['message'] ?? 'Login failed';
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('user_model');

    _user = null;
    _token = null;

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> register({
    required String email,
    required String firstName,
    required String lastName,
    required String mobile,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await http.post(
        Uri.parse(AppUrl.registration),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "firstName": firstName,
          "lastName": lastName,
          "mobile": mobile,
          "password": password,
        }),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = data["message"] ?? "Registration failed";
      }
    } catch (e) {
      _error = "Network error";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> updateProfile({
    required String id,
    required String email,
    required String firstName,
    required String lastName,
    required String mobile,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await http.post(
        Uri.parse(AppUrl.profileUpdate),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id": id,
          "email": email,
          "firstName": firstName,
          "lastName": lastName,
          "mobile": mobile,
        }),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode == 200 || data['success'] == true) {
        // Update local user model
        _user = UserModel(
          id: id,
          email: email,
          firstName: firstName,
          lastName: lastName,
          mobile: mobile,
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_model', jsonEncode(_user!.toJson()));

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = data['message'] ?? "Update failed";
      }
    } catch (e) {
      _error = "Network error";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
