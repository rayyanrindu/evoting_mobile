import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/api_service.dart';

class HistoryPage extends StatefulWidget {
  final String token;

  const HistoryPage({super.key, required this.token});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<dynamic> history = [];
  bool isLoading = true;
  String? errorMessage;

  static Color get backgroundColor => AppTheme.pageBackground;
  static const Color primaryColor = Color(0xFF245B91);
  static const Color textColor = Color(0xFF26364A);
  static const Color mutedColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFC5D0DE);
  static const Color lightBlue = Color(0xFFEAF1F8);
  static const Color successColor = Color(0xFF16866F);

  final List<Color> historyColors = const [
    Color(0xFF245B91),
    Color(0xFF8064B5),
    Color(0xFF16866F),
    Color(0xFFD58A35),
    Color(0xFFD45D83),
  ];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getVotingHistory(token: widget.token);

      if (!mounted) return;

      setState(() {
        final data = result['data'];
        history = data is List ? data : [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString().replaceFirst(' ', 'T'));

      return '${date.day.toString().padLeft(2, '0')} '
          '${monthName(date.month)} ${date.year}, '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return value.toString();
    }
  }

  String monthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    if (month < 1 || month > 12) return '-';
    return months[month - 1];
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return successColor;
      case 'completed':
        return primaryColor;
      case 'draft':
        return const Color(0xFFD58A35);
      default:
        return mutedColor;
    }
  }

  String statusText(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return 'Berlangsung';
      case 'completed':
        return 'Selesai';
      case 'draft':
        return 'Draft';
      default:
        return status;
    }
  }

  Color getHistoryColor(int index) {
    return historyColors[index % historyColors.length];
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
              Icons.history_rounded,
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
                    Icon(
                      Icons.receipt_long_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'RIWAYAT PARTISIPASI',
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
                'Riwayat Voting',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Lihat kembali pemilihan yang pernah kamu ikuti.',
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
                    'Partisipasimu tercatat dalam sistem',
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
              Icons.how_to_vote_rounded,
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
                  'Total Partisipasi',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${history.length} Pemilihan',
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

  Widget buildSectionTitle() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Aktivitas Pemilihan',
            style: TextStyle(
              fontSize: 18,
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
            '${history.length} Riwayat',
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

  Widget buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color color = mutedColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 9),
          SizedBox(
            width: 55,
            child: Text(
              label,
              style: const TextStyle(color: mutedColor, fontSize: 11),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHistoryCard(Map<String, dynamic> item, int index) {
    final status = item['status']?.toString() ?? '-';
    final color = getHistoryColor(index);
    final title = item['title']?.toString() ?? 'Tanpa Judul';

    final description =
        item['description']?.toString().trim().isNotEmpty == true
        ? item['description'].toString()
        : 'Tidak ada deskripsi';

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: cardDecoration(radius: 19),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 49,
                  height: 49,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.how_to_vote_rounded,
                    color: color,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: const TextStyle(
                          color: mutedColor,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5FA),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFDCE4ED)),
            ),
            child: Column(
              children: [
                buildInfoRow(
                  icon: Icons.calendar_month_rounded,
                  label: 'Mulai',
                  value: formatDate(item['start_date']),
                ),
                buildInfoRow(
                  icon: Icons.event_available_rounded,
                  label: 'Selesai',
                  value: formatDate(item['end_date']),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: successColor,
                  size: 19,
                ),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'Sudah memberikan suara',
                    style: TextStyle(
                      color: successColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor(status).withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText(status),
                    style: TextStyle(
                      color: statusColor(status),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 65),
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
            'Belum Ada Riwayat Voting',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 35),
          child: Text(
            'Riwayat pemilihan yang kamu ikuti akan muncul di halaman ini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedColor, fontSize: 12, height: 1.5),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: OutlinedButton.icon(
            onPressed: loadHistory,
            icon: const Icon(Icons.refresh),
            label: const Text('Muat Ulang'),
          ),
        ),
      ],
    );
  }

  Widget buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        const Icon(
          Icons.error_outline_rounded,
          size: 65,
          color: Colors.redAccent,
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Gagal Mengambil Riwayat',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Text(
            errorMessage ?? 'Terjadi kesalahan',
            textAlign: TextAlign.center,
            style: const TextStyle(color: mutedColor, fontSize: 12),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: ElevatedButton.icon(
            onPressed: loadHistory,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ),
      ],
    );
  }

  Widget buildHistoryContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: primaryColor),
      );
    }

    if (errorMessage != null) {
      return buildErrorState();
    }

    if (history.isEmpty) {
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
        ...history.asMap().entries.map(
          (entry) => buildHistoryCard(
            Map<String, dynamic>.from(entry.value),
            entry.key,
          ),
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
                  'Riwayat ini menampilkan pemilihan yang sudah kamu ikuti.',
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
          'Riwayat Voting',
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        backgroundColor: Colors.white,
        foregroundColor: textColor,
        elevation: 0,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadHistory,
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
              onRefresh: loadHistory,
              color: primaryColor,
              child: buildHistoryContent(),
            ),
          ),
        ],
      ),
    );
  }
}
