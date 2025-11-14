class AbsensiResponse {
  final String status;
  final dynamic message;

  AbsensiResponse({
    required this.status,
    required this.message,
  });

  factory AbsensiResponse.fromJson(Map<String, dynamic> json) {
    return AbsensiResponse(
      status: json["status"] ?? "error",
      message: json["message"],
    );
  }
}
