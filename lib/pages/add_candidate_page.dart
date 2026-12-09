import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddCandidatePage extends StatefulWidget {
  final String token;
  final int electionId;
  final String electionTitle;

  const AddCandidatePage({
    super.key,
    required this.token,
    required this.electionId,
    required this.electionTitle,
  });

  @override
  State<AddCandidatePage> createState() => _AddCandidatePageState();
}

class _AddCandidatePageState extends State<AddCandidatePage> {
  final nameController = TextEditingController();
  final visionController = TextEditingController();
  final missionController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    visionController.dispose();
    missionController.dispose();
    super.dispose();
  }

  Future<void> saveCandidate() async {
    if (nameController.text.trim().isEmpty) {
      showMessage('Nama kandidat wajib diisi');
      return;
    }

    if (visionController.text.trim().isEmpty) {
      showMessage('Visi kandidat wajib diisi');
      return;
    }

    if (missionController.text.trim().isEmpty) {
      showMessage('Misi kandidat wajib diisi');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await ApiService.createCandidate(
        token: widget.token,
        electionId: widget.electionId,
        name: nameController.text.trim(),
        vision: visionController.text.trim(),
        mission: missionController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kandidat berhasil ditambahkan'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget buildInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Kandidat'),
        backgroundColor: const Color(0xFF1769AA),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Kandidat',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pemilihan: ${widget.electionTitle}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 24),

            buildInput(
              label: 'Nama Kandidat',
              hint: 'Masukkan nama kandidat',
              controller: nameController,
            ),

            const SizedBox(height: 20),

            buildInput(
              label: 'Visi',
              hint: 'Masukkan visi kandidat',
              controller: visionController,
              maxLines: 4,
            ),

            const SizedBox(height: 20),

            buildInput(
              label: 'Misi',
              hint: 'Masukkan misi kandidat',
              controller: missionController,
              maxLines: 5,
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : saveCandidate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1769AA),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'Simpan Kandidat',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}