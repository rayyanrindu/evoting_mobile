import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/api_service.dart';
import 'election_page.dart';
import 'history_page.dart';
import 'activity_log_page.dart';
import 'user_management_page.dart';
import 'profile_page.dart';
import 'announcement_page.dart';
import 'login_page.dart';

class DashboardPage extends StatefulWidget {
  final String token;
  final Map<String, dynamic> user;

  const DashboardPage({super.key, required this.token, required this.user});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const Color primaryBlue = Color(0xFF2563EB);
  static Color get backgroundColor => AppTheme.pageBackground;

  bool isLoading = true;
  String? errorMessage;
  String? statsErrorMessage;

  List<dynamic> elections = [];

  int totalElections = 0;
  int activeElections = 0;
  int completedElections = 0;
  int totalCandidates = 0;

  int totalUsers = 0;
  int totalVoters = 0;
  int totalParticipation = 0;
  double participationPercentage = 0;

  bool get isAdmin => widget.user['role'] == 'admin';

  String get userName =>
      widget.user['name']?.toString() ??
      widget.user['username']?.toString() ??
      'Pengguna';

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
        statsErrorMessage = null;
      });
    }

    try {
      final electionResponse = await ApiService.getElections(widget.token);

      if (electionResponse['status'] != 'success') {
        throw Exception(
          electionResponse['message'] ?? 'Gagal mengambil data pemilihan',
        );
      }

      final List<dynamic> loadedElections = electionResponse['data'] is List
          ? electionResponse['data']
          : [];

      int active = 0;
      int completed = 0;
      int candidates = 0;

      for (final election in loadedElections) {
        final status = election['status']?.toString().toLowerCase() ?? '';

        if (status == 'active' || status == 'berlangsung') {
          active++;
        } else if (status == 'completed' || status == 'selesai') {
          completed++;
        }

        final electionId = int.tryParse(election['id'].toString());

        if (electionId != null) {
          try {
            final List<dynamic> candidateData = await ApiService.getCandidates(
              token: widget.token,
              electionId: electionId,
            );

            candidates += candidateData.length;
          } catch (_) {
            // Dashboard tetap berjalan jika kandidat gagal dimuat.
          }
        }
      }

      int users = 0;
      int voters = 0;
      int participation = 0;
      double percentage = 0;

      try {
        final statsResponse = await ApiService.getDashboardStatistics(
          token: widget.token,
        );

        if (statsResponse['status'] == 'success') {
          final data = statsResponse['data'] ?? {};

          users = int.tryParse(data['total_users']?.toString() ?? '0') ?? 0;

          voters = int.tryParse(data['total_voters']?.toString() ?? '0') ?? 0;

          participation =
              int.tryParse(data['total_participation']?.toString() ?? '0') ?? 0;

          percentage =
              double.tryParse(
                data['participation_percentage']?.toString() ?? '0',
              ) ??
              0;
        } else {
          statsErrorMessage = statsResponse['message']?.toString();
        }
      } catch (_) {
        statsErrorMessage = 'Statistik tambahan belum tersedia.';
      }

      if (!mounted) return;

      setState(() {
        elections = loadedElections;
        totalElections = loadedElections.length;
        activeElections = active;
        completedElections = completed;
        totalCandidates = candidates;

        totalUsers = users;
        totalVoters = voters;
        totalParticipation = participation;
        participationPercentage = percentage.clamp(0, 100).toDouble();

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> openElectionPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ElectionPage(token: widget.token, user: widget.user),
      ),
    );

    loadDashboard();
  }

  void openHistoryPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HistoryPage(token: widget.token)),
    );
  }

  void openActivityLogPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ActivityLogPage(token: widget.token)),
    );
  }

  void openUserManagementPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserManagementPage(token: widget.token),
      ),
    );
  }

  void openProfilePage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProfilePage(token: widget.token)),
    );
  }

  void openAnnouncementPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AnnouncementPage(token: widget.token, user: widget.user),
      ),
    );
  }

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari aplikasi?'),
        content: const Text(
          'Apakah kamu yakin ingin mengakhiri sesi sekarang?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    }
  }

  String formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
  }

  Widget sectionTitle(String title, String subtitle, {Widget? trailing}) {
    final children = <Widget>[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF172554),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Color(0xFF8491A5)),
            ),
          ],
        ),
      ),
    ];

    if (trailing != null) {
      children.add(trailing);
    }

    return Row(children: children);
  }

  Widget statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFC4CFDC), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.09),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  Icon(
                    Icons.trending_up_rounded,
                    color: color.withValues(alpha: 0.65),
                    size: 19,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF172554),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget colorfulWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF173B8F), Color(0xFF2563EB), Color(0xFF06B6D4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -25,
            top: -35,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.09),
              ),
            ),
          ),
          Positioned(
            right: 48,
            bottom: -65,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        isAdmin ? 'ADMINISTRATOR' : 'VOTER ACCOUNT',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Selamat datang,',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      userName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isAdmin
                          ? 'Kelola pemilihan dengan mudah dan transparan.'
                          : 'Gunakan hak pilihmu untuk menentukan pilihan.',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: 135,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.13),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.how_to_vote_rounded,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 12,
                        child: floatingIcon(
                          Icons.verified_rounded,
                          const Color(0xFF34D399),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        bottom: 12,
                        child: floatingIcon(
                          Icons.star_rounded,
                          const Color(0xFFFBBF24),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget floatingIcon(IconData icon, Color color) {
    return Container(
      width: 35,
      height: 35,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 21),
    );
  }

  Widget participationCard() {
    final percentage = participationPercentage.clamp(0, 100).toDouble();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFC4CFDC), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.donut_large_rounded,
                color: Color(0xFF7C3AED),
                size: 21,
              ),
              SizedBox(width: 9),
              Text(
                'Partisipasi Pemilih',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: Color(0xFF172554),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              SizedBox(
                width: 105,
                height: 105,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: CircularProgressIndicator(
                        value: percentage / 100,
                        strokeWidth: 11,
                        backgroundColor: const Color(0xFFEDE9FE),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF8B5CF6),
                        ),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF5B21B6),
                          ),
                        ),
                        const Text(
                          'Partisipasi',
                          style: TextStyle(
                            fontSize: 9,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    participationInfo(
                      'Total pemilih',
                      formatNumber(totalVoters),
                      const Color(0xFF2563EB),
                    ),
                    const SizedBox(height: 14),
                    participationInfo(
                      'Sudah memilih',
                      formatNumber(totalParticipation),
                      const Color(0xFF10B981),
                    ),
                    const SizedBox(height: 14),
                    participationInfo(
                      'Belum memilih',
                      formatNumber(
                        (totalVoters - totalParticipation).clamp(
                          0,
                          totalVoters,
                        ),
                      ),
                      const Color(0xFFF59E0B),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (statsErrorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              statsErrorMessage!,
              style: const TextStyle(fontSize: 10, color: Colors.orange),
            ),
          ],
        ],
      ),
    );
  }

  Widget participationInfo(String title, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Color(0xFF172554),
          ),
        ),
      ],
    );
  }

  Widget menuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.10)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: color, size: 25),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF172554),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  height: 1.4,
                  color: Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 17,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget recentElectionCard(dynamic election) {
    final title =
        election['title']?.toString() ??
        election['name']?.toString() ??
        'Pemilihan';

    final description =
        election['description']?.toString() ?? 'Informasi pemilihan';

    final status = election['status']?.toString() ?? 'Tidak diketahui';

    final normalizedStatus = status.toLowerCase();

    final bool isActive =
        normalizedStatus == 'active' || normalizedStatus == 'berlangsung';

    final bool isCompleted =
        normalizedStatus == 'completed' || normalizedStatus == 'selesai';

    final Color statusColor = isActive
        ? const Color(0xFF10B981)
        : isCompleted
        ? const Color(0xFF64748B)
        : const Color(0xFFF59E0B);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFC4CFDC), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF26364A).withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.how_to_vote_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172554),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
        ],
      ),
    );
  }

  Widget buildErrorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFC4CFDC), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF26364A).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 48,
            color: Color(0xFFF59E0B),
          ),
          const SizedBox(height: 12),
          const Text(
            'Data belum dapat dimuat',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 7),
          Text(
            errorMessage ?? 'Terjadi kesalahan.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 15),
          FilledButton.icon(
            onPressed: loadDashboard,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  Widget buildDashboardContent(bool wide) {
    final statCards = [
      statCard(
        title: 'Total Pemilihan',
        value: formatNumber(totalElections),
        icon: Icons.ballot_rounded,
        color: const Color(0xFF2563EB),
        description: 'Seluruh pemilihan',
      ),
      statCard(
        title: 'Pemilihan Aktif',
        value: formatNumber(activeElections),
        icon: Icons.play_circle_fill_rounded,
        color: const Color(0xFF10B981),
        description: 'Sedang berlangsung',
      ),
      statCard(
        title: 'Total Kandidat',
        value: formatNumber(totalCandidates),
        icon: Icons.groups_rounded,
        color: const Color(0xFFF59E0B),
        description: 'Kandidat terdaftar',
      ),
      statCard(
        title: 'Pemilihan Selesai',
        value: formatNumber(completedElections),
        icon: Icons.task_alt_rounded,
        color: const Color(0xFF8B5CF6),
        description: 'Telah diselesaikan',
      ),
    ];

    final menuCards = <Widget>[
      menuCard(
        title: 'Pemilihan',
        subtitle: 'Kelola dan lihat pemilihan',
        icon: Icons.how_to_vote_rounded,
        color: const Color(0xFF2563EB),
        onTap: openElectionPage,
      ),
      if (isAdmin)
        menuCard(
          title: 'Pengguna',
          subtitle: 'Kelola akun pengguna',
          icon: Icons.manage_accounts_rounded,
          color: const Color(0xFF8B5CF6),
          onTap: openUserManagementPage,
        ),
      if (isAdmin)
        menuCard(
          title: 'Aktivitas',
          subtitle: 'Pantau aktivitas sistem',
          icon: Icons.history_rounded,
          color: const Color(0xFFF59E0B),
          onTap: openActivityLogPage,
        ),
      if (!isAdmin)
        menuCard(
          title: 'Riwayat',
          subtitle: 'Lihat riwayat pemilihan',
          icon: Icons.receipt_long_rounded,
          color: const Color(0xFF10B981),
          onTap: openHistoryPage,
        ),
      menuCard(
        title: 'Pengumuman',
        subtitle: 'Informasi terbaru',
        icon: Icons.campaign_rounded,
        color: const Color(0xFFEC4899),
        onTap: openAnnouncementPage,
      ),
      menuCard(
        title: 'Profil Saya',
        subtitle: 'Kelola informasi akun',
        icon: Icons.account_circle_rounded,
        color: const Color(0xFF06B6D4),
        onTap: openProfilePage,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        colorfulWelcomeCard(),
        const SizedBox(height: 27),

        sectionTitle('Ringkasan Sistem', 'Informasi umum E-Voting'),
        const SizedBox(height: 14),

        GridView.count(
          crossAxisCount: wide ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 13,
          mainAxisSpacing: 13,
          childAspectRatio: wide ? 1.12 : 0.88,
          children: statCards,
        ),

        const SizedBox(height: 27),

        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionTitle(
                      'Partisipasi Pemilih',
                      'Statistik keikutsertaan pemilih',
                    ),
                    const SizedBox(height: 14),
                    participationCard(),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionTitle('Aktivitas Cepat', 'Akses fitur aplikasi'),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 225,
                      child: GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.15,
                        children: menuCards.take(4).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        else ...[
          sectionTitle(
            'Partisipasi Pemilih',
            'Statistik keikutsertaan pemilih',
          ),
          const SizedBox(height: 14),
          participationCard(),
          const SizedBox(height: 27),
          sectionTitle('Menu Utama', 'Akses fitur aplikasi'),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.92,
            children: menuCards,
          ),
        ],

        if (wide) ...[
          const SizedBox(height: 27),
          sectionTitle('Menu Lainnya', 'Fitur tambahan aplikasi'),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: menuCards.skip(4).toList(),
          ),
        ],

        const SizedBox(height: 27),

        sectionTitle(
          'Pemilihan Terbaru',
          'Daftar pemilihan yang tersedia',
          trailing: TextButton(
            onPressed: openElectionPage,
            child: const Text('Lihat semua'),
          ),
        ),
        const SizedBox(height: 14),

        if (elections.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFC4CFDC), width: 1),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF26364A).withValues(alpha: 0.06),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Column(
              children: [
                Icon(Icons.ballot_outlined, size: 40, color: Color(0xFF94A3B8)),
                SizedBox(height: 8),
                Text(
                  'Belum ada data pemilihan',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                ),
              ],
            ),
          )
        else
          ...elections.take(4).map(recentElectionCard),

        const SizedBox(height: 25),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF172554), Color(0xFF1D4ED8)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(Icons.security_rounded, color: Colors.white, size: 27),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'E-Voting System',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Pemilihan digital yang mudah, aman, dan transparan.',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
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
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFFC4CFDC), width: 1),
        ),
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 39,
              height: 39,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.how_to_vote_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'E-Voting',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF172554),
                  ),
                ),
                Text(
                  'DIGITAL ELECTION SYSTEM',
                  style: TextStyle(
                    fontSize: 8,
                    letterSpacing: 1.1,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: loadDashboard,
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF2563EB)),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFEF4444)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryBlue))
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: buildErrorState(),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 850;

                return RefreshIndicator(
                  onRefresh: loadDashboard,
                  color: primaryBlue,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1150),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: wide ? 28 : 18,
                            vertical: 16,
                          ),
                          child: buildDashboardContent(wide),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
