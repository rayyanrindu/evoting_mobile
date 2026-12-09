import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddElectionPage extends StatefulWidget {
  final String token;

  const AddElectionPage({
    super.key,
    required this.token,
  });

  @override
  State<AddElectionPage> createState() => _AddElectionPageState();
}

class _AddElectionPageState extends State<AddElectionPage> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime? startDate;
  TimeOfDay? startTime;

  DateTime? endDate;
  TimeOfDay? endTime;

  bool isLoading = false;

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // MEMILIH TANGGAL
  Future<DateTime?> selectDate() async {
    return await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
  }

  // MEMILIH JAM
  Future<TimeOfDay?> selectTime() async {
    return await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
  }

  // FORMAT TANGGAL DAN JAM
  String formatDateTime(DateTime date, TimeOfDay time) {
    final formattedDate =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    final formattedTime =
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:00';

    return '$formattedDate $formattedTime';
  }

  // TAMPILKAN TANGGAL DAN JAM
  String displayDateTime(DateTime? date, TimeOfDay? time) {
    if (date == null || time == null) {
      return 'Pilih tanggal dan jam';
    }

    final formattedDate =
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';

    final formattedTime =
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';

    return '$formattedDate - $formattedTime';
  }

  // MEMILIH WAKTU MULAI
  Future<void> chooseStartDateTime() async {
    final date = await selectDate();

    if (date == null || !mounted) return;

    final time = await selectTime();

    if (time == null || !mounted) return;

    setState(() {
      startDate = date;
      startTime = time;
    });
  }

  // MEMILIH WAKTU SELESAI
  Future<void> chooseEndDateTime() async {
    final date = await selectDate();

    if (date == null || !mounted) return;

    final time = await selectTime();

    if (time == null || !mounted) return;

    setState(() {
      endDate = date;
      endTime = time;
    });
  }

  // MENYIMPAN PEMILIHAN
  Future<void> saveElection() async {
    if (titleController.text.trim().isEmpty) {
      showMessage('Nama pemilihan harus diisi');
      return;
    }

    if (descriptionController.text.trim().isEmpty) {
      showMessage('Deskripsi harus diisi');
      return;
    }

    if (startDate == null || startTime == null) {
      showMessage('Waktu mulai harus dipilih');
      return;
    }

    if (endDate == null || endTime == null) {
      showMessage('Waktu selesai harus dipilih');
      return;
    }

    final start = DateTime(
      startDate!.year,
      startDate!.month,
      startDate!.day,
      startTime!.hour,
      startTime!.minute,
    );

    final end = DateTime(
      endDate!.year,
      endDate!.month,
      endDate!.day,
      endTime!.hour,
      endTime!.minute,
    );

    if (!end.isAfter(start)) {
      showMessage('Waktu selesai harus setelah waktu mulai');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await ApiService.createElection(
        token: widget.token,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        startDate: formatDateTime(startDate!, startTime!),
        endDate: formatDateTime(endDate!, endTime!),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pemilihan berhasil ditambahkan'),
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

  // KOMPONEN INPUT
  Widget buildInput({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
      ],
    );
  }

  // KOMPONEN PEMILIHAN TANGGAL
  Widget buildDateButton({
    required String label,
    required String value,
    required VoidCallback onPressed,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onPressed,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month),
                const SizedBox(width: 12),
                Expanded(child: Text(value)),
                const Icon(Icons.arrow_drop_down),
              ],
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
        title: const Text('Tambah Pemilihan'),
        backgroundColor: const Color(0xFF1769AA),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Pemilihan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            buildInput(
              label: 'Nama Pemilihan',
              controller: titleController,
              hint: 'Contoh: Pemilihan Ketua Kelas',
            ),

            const SizedBox(height: 20),

            buildInput(
              label: 'Deskripsi',
              controller: descriptionController,
              hint: 'Masukkan deskripsi pemilihan',
              maxLines: 3,
            ),

            const SizedBox(height: 20),

            buildDateButton(
              label: 'Waktu Mulai',
              value: displayDateTime(startDate, startTime),
              onPressed: chooseStartDateTime,
            ),

            const SizedBox(height: 20),

            buildDateButton(
              label: 'Waktu Selesai',
              value: displayDateTime(endDate, endTime),
              onPressed: chooseEndDateTime,
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pemilihan baru akan dibuat dengan status Draft.',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : saveElection,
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
                        'Simpan Pemilihan',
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