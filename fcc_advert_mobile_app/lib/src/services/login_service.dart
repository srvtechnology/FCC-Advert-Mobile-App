import 'package:dio/dio.dart';

import '../client.dart';

class LoginService{
  //https://wardc.srvtechnology.com/public/api/payment-app-user-login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print("📩 Email: $email");
      print("🔒 Password: $password");
      print("🚀 Login service called");

      final response = await apiClient.post(
        "/payment-app-user-login",
        data: {
          "email": email,
          "password": password,
        },
      );

      // 🟢 Handle success or known failure (like "User not found")
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting: {"success":true/false,"message":"...","token":"..."}
        return {
          "status": response.statusCode,
          "success": data["success"] ?? false,
          "message": data["message"] ?? "Unknown response message",
          "token": data["token"],
        };
      }

      // 🟡 Handle other unexpected codes
      return {
        "status": response.statusCode,
        "success": false,
        "message": response.data?["message"] ?? "Unexpected error occurred.",
      };
    } catch (err) {
      if (err is DioException) {
        print("❌ Dio error: ${err.message}");
        print("📡 Dio response: ${err.response?.data}");
        print("🔢 Status code: ${err.response?.statusCode}");

        // Even API failures (like 400, 401) might have valid JSON with message
        final data = err.response?.data;
        return {
          "status": err.response?.statusCode ?? 500,
          "success": false,
          "message": data?["message"] ?? "Login failed. Please try again.",
        };
      } else {
        print("⚠️ Other error: $err");
        return {
          "status": 500,
          "success": false,
          "message":
          "An unexpected error occurred. Please check your connection and try again.",
        };
      }
    }
  }





  Future<dynamic> verifyOtp(String otp, String email) async{
    try{
      final response = await apiClient.post("/verify-otp",data: {
        "email":email,
        "otp": otp
      });
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "status": response.statusCode,
          "message": "Login Successful!",
          "data": response.data // Include any additional data from the response
        };
      }_13

      // Handle unexpected status codes
      return {
        "status": response.statusCode,
        "message": response.data?["error"] ?? "Login failed. Please try again."
      };
    }catch(err){
      return {
        "status": 500,
        "message": "An error occurred. Please check your connection and try again."
      };
    }
  }
}