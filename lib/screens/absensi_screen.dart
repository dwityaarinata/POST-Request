import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:device_info_plus/device_info_plus.dart';

import '../models/absensi_request.dart';
import '../services/absensi_service.dart';
import '../utils/validators.dart';

class AbsensiScreen extends StatefulWidget {
  const AbsensiScreen({super.key});

  @override
  State<AbsensiScreen> createState() => _AbsensiScreenState();
}

class _AbsensiScreenState extends State<AbsensiScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nama = TextEditingController();
  final _nim = TextEditingController();
  final _kelas = TextEditingController();
  final _device = TextEditingController();

  String? _jenisKelamin;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _device.text = "Mendeteksi device...";
    _detectDevice();
  }

  //  Mendeteksi Device (Web / Android / iOS / Windows / Mac / Linux)
  Future<void> _detectDevice() async {
    final info = DeviceInfoPlugin();
    String device = "Unknown Device";

    try {
      if (kIsWeb) {
        final web = await info.webBrowserInfo;
        device = web.userAgent ?? "Web Browser";
      } else {
        try {
          final android = await info.androidInfo;
          device = "${android.manufacturer} ${android.model}";
        } catch (_) {
          try {
            final ios = await info.iosInfo;
            device = "${ios.name} ${ios.model}";
          } catch (_) {
            try {
              final win = await info.windowsInfo;
              device = win.computerName ?? "Windows";
            } catch (_) {
              try {
                final mac = await info.macOsInfo;
                device = mac.model ?? "Mac";
              } catch (_) {
                device = "Unknown Device";
              }
            }
          }
        }
      }
    } catch (e) {
      device = "Unknown Device";
    }

    if (!mounted) return;
    setState(() => _device.text = device);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_jenisKelamin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pilih jenis kelamin")),
      );
      return;
    }

    setState(() => _loading = true);

    final req = AbsensiRequest(
      nama: _nama.text.trim(),
      nim: _nim.text.trim(),
      kelas: _kelas.text.trim(),
      jenisKelamin: _jenisKelamin!,
      device: _device.text.trim(),
    );

    final resp = await AbsensiService.submitAbsensi(req);

    setState(() => _loading = false);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(resp.status == "success" ? "Berhasil" : "Gagal"),
        content: Text(resp.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        title: const Text("Form Absensi"),
        centerTitle: true,
        elevation: 1,
      ),

      body: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.only(top: 16),
          width: 400, // supaya rapi di web
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 255, 255, 255),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                blurRadius: 12,
                color: Colors.black.withOpacity(0.1),
              )
            ],
          ),

          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // HEADER
                const Text(
                  "Absensi Kehadiran",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                // NAMA
                TextFormField(
                  controller: _nama,
                  decoration: _input("Nama Lengkap"),
                  validator: (v) => validateNotEmpty(v, "Nama"),
                ),

                const SizedBox(height: 12),

                // NIM
                TextFormField(
                  controller: _nim,
                  decoration: _input("NIM"),
                  validator: validateNim,
                  keyboardType: TextInputType.number,
                ),

                const SizedBox(height: 12),

                // KELAS
                TextFormField(
                  controller: _kelas,
                  decoration: _input("Kelas"),
                  validator: (v) => validateNotEmpty(v, "Kelas"),
                ),

                const SizedBox(height: 12),

                // JENIS KELAMIN
                DropdownButtonFormField(
                  value: _jenisKelamin,
                  decoration: _input("Jenis Kelamin"),
                  items: const [
                    DropdownMenuItem(
                        value: "Laki-Laki", child: Text("Laki-Laki")),
                    DropdownMenuItem(
                        value: "Perempuan", child: Text("Perempuan")),
                  ],
                  onChanged: (v) => setState(() => _jenisKelamin = v),
                  validator: (v) =>
                      v == null ? "Pilih jenis kelamin" : null,
                ),

                const SizedBox(height: 12),

                // DEVICE (READ ONLY)
                TextFormField(
                  controller: _device,
                  readOnly: true,
                  decoration: _input("Device"),
                ),

                const SizedBox(height: 25),

                // BUTTON SUBMIT
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _loading
                        ? const CircularProgressIndicator()
                        : const Text(
                            "Kirim Absensi",
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _input(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
    );
  }
}
