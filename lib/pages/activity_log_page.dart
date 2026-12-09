import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/api_service.dart';

class ActivityLogPage extends StatefulWidget {
  final String token;

  const ActivityLogPage({super.key, required this.token});

  @override
  State<ActivityLogPage> createState() => _ActivityLogPageState();
}

class _ActivityLogPageState extends State<ActivityLogPage> {
  List<dynamic> activityLogs = [];

  bool isLoading = true;
  String? errorMessage;

  static Color get backgroundColor => AppTheme.pageBackground;
  static const Color primaryColor = Color(0xFF245B91);
  static const Color textColor = Color(0xFF26364A);
  static const Color mutedColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFC5D0DE);
  static const Color lightBlue = Color(0xFFEAF1F8);
  static const Color successColor = Color(0xFF16866F);

  @override
  void initState() {
    super.initState();
    loadActivityLogs();
  }

  // Mengambil data aktivitas dari backend
  Future<void> loadActivityLogs() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getActivityLogs(token: widget.token);

      if (!mounted) return;

      setState(() {
        final data = result['data'];
        activityLogs = data is List ? data : [];
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
        isLoading = false;
      });
    }
  }

  // Mengubah format tanggal
  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString().replaceFirst(' ', 'T'));

      final localDate = date.toLocal();

      String twoDigits(int number) => number.toString().padLeft(2, '0');

      return '${twoDigits(localDate.day)}/'
          '${twoDigits(localDate.month)}/'
          '${localDate.year} '
          '${twoDigits(localDate.hour)}:'
          '${twoDigits(localDate.minute)}';
    } catch (_) {
      return value.toString();
    }
  }

  // Warna ikon aktivitas
  Color getActivityColor(String activity) {
    final value = activity.toLowerCase();

    if (value.contains('voting')) {
      return successColor;
    }

    if (value.contains('login') || value.contains('logout')) {
      return const Color(0xFF8064B5);
    }

    if (value.contains('delete') || value.contains('hapus')) {
      return const Color(0xFFD45D5D);
    }

    if (value.contains('update') || value.contains('edit')) {
      return const Color(0xFFD58A35);
    }

    return primaryColor;
  }

  IconData getActivityIcon(String activity) {
    final value = activity.toLowerCase();

    if (value.contains('voting')) {
      return Icons.how_to_vote_rounded;
    }

    if (value.contains('login')) {
      return Icons.login_rounded;
    }

    if (value.contains('logout')) {
      return Icons.logout_rounded;
    }

    if (value.contains('delete') || value.contains('hapus')) {
      return Icons.delete_outline_rounded;
    }

    if (value.contains('update') || value.contains('edit')) {
      return Icons.edit_note_rounded;
    }

    if (value.contains('register') || value.contains('daftar')) {
      return Icons.person_add_alt_1_rounded;
    }

    return Icons.assignment_outlined;
  }

  BoxDecoration cardDecoration({double radius = 18}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF26364A).withValues(alpha: 0.045),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // Header halaman
  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF173D64), Color(0xFF245B91), Color(0xFF3D7FB5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -15,
            child: Icon(
              Icons.manage_history_rounded,
              size: 120,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.security_rounded, color: Colors.white, size: 15),
                    SizedBox(width: 7),
                    Text(
                      'MONITORING SISTEM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Log Aktivitas',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pantau aktivitas pengguna dalam sistem E-Voting.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Icon(
                    Icons.verified_user_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Aktivitas tercatat secara otomatis',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Ringkasan aktivitas
  Widget buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.history_rounded,
              size: 28,
              color: primaryColor,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Aktivitas',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${activityLogs.length} Aktivitas',
                  style: const TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 23,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: successColor,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  // Judul daftar
  Widget buildSectionTitle() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Riwayat Aktivitas Pengguna',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: lightBlue,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Text(
            '${activityLogs.length} Log',
            style: const TextStyle(
              color: primaryColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // Card aktivitas
  Widget buildActivityCard(Map<String, dynamic> log) {
    final activity = log['activity']?.toString() ?? 'Aktivitas tidak diketahui';

    final userId = log['user_id']?.toString() ?? '-';

    final color = getActivityColor(activity);
    final icon = getActivityIcon(activity);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(radius: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 23),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline_rounded,
                      size: 15,
                      color: mutedColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ID Pengguna: $userId',
                        style: const TextStyle(color: mutedColor, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 15,
                      color: mutedColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        formatDate(log['created_at']),
                        style: const TextStyle(fontSize: 12, color: mutedColor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }

  // Tampilan loading
  Widget buildLoadingState() {
    return const Center(child: CircularProgressIndicator(color: primaryColor));
  }

  // Tampilan error
  Widget buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 90),
        const Icon(
          Icons.error_outline_rounded,
          size: 65,
          color: Colors.redAccent,
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Gagal Memuat Log Aktivitas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            errorMessage ?? 'Terjadi kesalahan',
            textAlign: TextAlign.center,
            style: const TextStyle(color: mutedColor, fontSize: 12),
          ),
        ),
        Center(
          child: ElevatedButton.icon(
            onPressed: loadActivityLogs,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ),
      ],
    );
  }

  // Tampilan kosong
  Widget buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 100),
        Center(
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: borderColor),
            ),
            child: const Icon(
              Icons.history_rounded,
              size: 65,
              color: primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'Belum Ada Aktivitas',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Aktivitas pengguna akan muncul di sini.',
            style: TextStyle(color: mutedColor, fontSize: 12),
          ),
        ),
      ],
    );
  }

  // Konten utama
  Widget buildContent() {
    if (isLoading) {
      return buildLoadingState();
    }

    if (errorMessage != null) {
      return buildErrorState();
    }

    if (activityLogs.isEmpty) {
      return buildEmptyState();
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 25),
      children: [
        buildSummaryCard(),
        const SizedBox(height: 25),
        buildSectionTitle(),
        const SizedBox(height: 15),
        ...activityLogs.map(
          (log) => buildActivityCard(Map<String, dynamic>.from(log)),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: lightBlue,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: borderColor),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: primaryColor, size: 19),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Log aktivitas digunakan untuk memantau riwayat tindakan pengguna dalam sistem E-Voting.',
                  style: TextStyle(
                    color: Color(0xFF45647D),
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Log Aktivitas',
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        backgroundColor: Colors.white,
        foregroundColor: textColor,
        elevation: 0,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadActivityLogs,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: Column(
        children: [
          buildHeader(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: loadActivityLogs,
              color: primaryColor,
              child: buildContent(),
            ),
          ),
        ],
      ),
    );
  }
}
