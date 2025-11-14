import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/absensi_request.dart';
import '../models/absensi_response.dart';

class AbsensiService {
  static const String baseUrl =
      "https://script.google.com/macros/s/AKfycbzju05s5RZxxdNul3zue0GvYxxxx/exec";

  static Future<AbsensiResponse> submitAbsensi(
      AbsensiRequest request) async {
    try {
      final res = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(request.toJson()),
      );

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return AbsensiResponse.fromJson(json);
      }

      return AbsensiResponse(
          status: "error", message: "HTTP ${res.statusCode}");
    } catch (e) {
      return AbsensiResponse(status: "error", message: e.toString());
    }
  }
}
