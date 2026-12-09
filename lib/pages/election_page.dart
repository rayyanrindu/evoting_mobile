import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/api_service.dart';
import 'add_election_page.dart';
import 'candidate_page.dart';
import 'voting_page.dart';
import 'results_page.dart';

class ElectionPage extends StatefulWidget {
  final String token;
  final Map<String, dynamic> user;

  const ElectionPage({super.key, required this.token, required this.user});

  @override
  State<ElectionPage> createState() => _ElectionPageState();
}

class _ElectionPageState extends State<ElectionPage> {
  List<dynamic> elections = [];
  bool isLoading = true;
  bool isProcessing = false;
  String searchQuery = '';

  bool get isAdmin => widget.user['role'] == 'admin';

  @override
  void initState() {
    super.initState();
    loadElections();
  }

  Future<void> loadElections() async {
    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      final response = await ApiService.getElections(widget.token);

      if (!mounted) return;

      if (response['status'] == 'success') {
        setState(() {
          elections = response['data'] ?? [];
        });
      } else {
        showMessage(response['message'] ?? 'Gagal mengambil data pemilihan');
      }
    } catch (e) {
      showMessage('Kesalahan: $e');
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  List<dynamic> get filteredElections {
    if (searchQuery.trim().isEmpty) return elections;

    return elections.where((item) {
      final title = (item['title'] ?? '').toString().toLowerCase();
      final description = (item['description'] ?? '').toString().toLowerCase();

      return title.contains(searchQuery.toLowerCase()) ||
          description.contains(searchQuery.toLowerCase());
    }).toList();
  }

  int get activeCount => elections.where((item) {
    return (item['status'] ?? '').toString().toLowerCase() == 'active';
  }).length;

  int get completedCount => elections.where((item) {
    return (item['status'] ?? '').toString().toLowerCase() == 'completed';
  }).length;

  int get draftCount => elections.where((item) {
    final status = (item['status'] ?? 'draft').toString().toLowerCase();
    return status != 'active' && status != 'completed';
  }).length;

  void openCandidates(Map<String, dynamic> election) {
    final electionId = int.parse(election['id'].toString());

    if (isAdmin) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CandidatePage(
            token: widget.token,
            electionId: electionId,
            electionTitle: election['title'] ?? 'Pemilihan',
            isAdmin: true,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VotingPage(
            token: widget.token,
            electionId: electionId,
            electionTitle: election['title'] ?? 'Pemilihan',
          ),
        ),
      );
    }
  }

  void openResults(Map<String, dynamic> election) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResultsPage(
          token: widget.token,
          electionId: int.parse(election['id'].toString()),
          electionTitle: election['title'] ?? 'Pemilihan',
        ),
      ),
    );
  }

  Future<void> addElection() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddElectionPage(token: widget.token),
      ),
    );

    if (result == true) {
      loadElections();
    }
  }

  Future<void> changeStatus(
    Map<String, dynamic> election,
    String status,
  ) async {
    setState(() => isProcessing = true);

    try {
      final response = await ApiService.updateElectionStatus(
        widget.token,
        int.parse(election['id'].toString()),
        status,
      );

      if (response['status'] == 'success') {
        showMessage('Status pemilihan berhasil diubah');
        await loadElections();
      } else {
        showMessage(response['message'] ?? 'Gagal mengubah status');
      }
    } catch (e) {
      showMessage('Kesalahan: $e');
    }

    if (mounted) {
      setState(() => isProcessing = false);
    }
  }

  Future<void> deleteElection(Map<String, dynamic> election) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Pemilihan?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus "${election['title']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Hapus'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => isProcessing = true);

    try {
      final response = await ApiService.deleteElection(
        widget.token,
        int.parse(election['id'].toString()),
      );

      if (response['status'] == 'success') {
        showMessage('Pemilihan berhasil dihapus');
        await loadElections();
      } else {
        showMessage(response['message'] ?? 'Gagal menghapus pemilihan');
      }
    } catch (e) {
      showMessage('Kesalahan: $e');
    }

    if (mounted) {
      setState(() => isProcessing = false);
    }
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF16A36A);
      case 'completed':
        return const Color(0xFF64748B);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  String statusText(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return 'Aktif';
      case 'completed':
        return 'Selesai';
      default:
        return 'Draft';
    }
  }

  String formatDate(dynamic date) {
    if (date == null) return '-';

    try {
      final parsed = DateTime.parse(date.toString());

      return '${parsed.day.toString().padLeft(2, '0')}-'
          '${parsed.month.toString().padLeft(2, '0')}-'
          '${parsed.year} '
          '${parsed.hour.toString().padLeft(2, '0')}:'
          '${parsed.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return date.toString();
    }
  }

  Widget buildStatCard(String title, int value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC9D4E1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263445),
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8492A6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF145DA0), Color(0xFF2385C5), Color(0xFF38B6D8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -18,
            child: Icon(
              Icons.how_to_vote_rounded,
              size: 115,
              color: Colors.white.withValues(alpha: 0.13),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'E-VOTING SYSTEM',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                isAdmin ? 'Kelola Pemilihan' : 'Ayo Gunakan Hak Suaramu!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                isAdmin
                    ? 'Atur dan pantau seluruh kegiatan pemilihan.'
                    : 'Lihat pemilihan yang tersedia dan berikan suaramu.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: Colors.white,
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Pemilihan aman dan transparan',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: 11,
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

  Widget buildSearchField() {
    return TextField(
      onChanged: (value) {
        setState(() => searchQuery = value);
      },
      decoration: InputDecoration(
        hintText: 'Cari nama pemilihan...',
        prefixIcon: const Icon(Icons.search, color: Color(0xFF2385C5)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFC9D4E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF2385C5), width: 1.5),
        ),
      ),
    );
  }

  Widget buildElectionCard(Map<String, dynamic> election) {
    final status = election['status']?.toString() ?? 'draft';
    final isCompleted = status.toLowerCase() == 'completed';
    final color = statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFC5D0DE), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openCandidates(election),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE0F2FE), Color(0xFFDCEAFE)],
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.how_to_vote_rounded,
                      color: Color(0xFF1769AA),
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          election['title'] ?? 'Tanpa Judul',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF263445),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.11),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statusText(status),
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isAdmin)
                    PopupMenuButton<String>(
                      tooltip: 'Menu pemilihan',
                      onSelected: (value) {
                        if (value == 'delete') {
                          deleteElection(election);
                        } else {
                          changeStatus(election, value);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'draft',
                          child: Text('Jadikan Draft'),
                        ),
                        PopupMenuItem(value: 'active', child: Text('Aktifkan')),
                        PopupMenuItem(
                          value: 'completed',
                          child: Text('Selesaikan'),
                        ),
                        PopupMenuDivider(),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 19,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Hapus Pemilihan',
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                election['description'] ?? 'Tidak ada deskripsi',
                style: const TextStyle(
                  color: Color(0xFF718096),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFDCE3EC)),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 17,
                    color: Color(0xFF2385C5),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mulai: ${formatDate(election['start_date'])}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF718096),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  const Icon(
                    Icons.event_available_outlined,
                    size: 17,
                    color: Color(0xFF8B5CF6),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Selesai: ${formatDate(election['end_date'])}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF718096),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: isCompleted
                    ? OutlinedButton.icon(
                        onPressed: () => openResults(election),
                        icon: const Icon(Icons.bar_chart_rounded),
                        label: const Text('Lihat Hasil Pemilihan'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1769AA),
                          side: const BorderSide(color: Color(0xFFB9D9F2)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: () => openCandidates(election),
                        icon: Icon(
                          isAdmin
                              ? Icons.groups_rounded
                              : Icons.how_to_vote_rounded,
                        ),
                        label: Text(
                          isAdmin ? 'Kelola Kandidat' : 'Lihat Kandidat',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1769AA),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F3FC),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.ballot_outlined,
                size: 55,
                color: Color(0xFF2385C5),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum Ada Pemilihan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263445),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isAdmin
                  ? 'Silakan tambahkan pemilihan baru melalui tombol tambah.'
                  : 'Saat ini belum ada pemilihan yang tersedia.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF8492A6),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleElections = filteredElections;

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        title: const Text(
          'Daftar Pemilihan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: loadElections,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF1769AA)),
          ),
          const SizedBox(width: 5),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: addElection,
              backgroundColor: const Color(0xFF1769AA),
              foregroundColor: Colors.white,
              elevation: 4,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Tambah Pemilihan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: Stack(
        children: [
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(color: Color(0xFF1769AA)),
            )
          else
            RefreshIndicator(
              onRefresh: loadElections,
              color: const Color(0xFF1769AA),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 700;

                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 28 : 16,
                      vertical: 20,
                    ),
                    children: [
                      buildHeader(),
                      const SizedBox(height: 22),
                      const Text(
                        'Ringkasan Pemilihan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF263445),
                        ),
                      ),
                      const SizedBox(height: 13),
                      GridView.count(
                        crossAxisCount: isWide ? 4 : 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: isWide ? 1.9 : 1.65,
                        children: [
                          buildStatCard(
                            'Total',
                            elections.length,
                            Icons.ballot_rounded,
                            const Color(0xFF2385C5),
                          ),
                          buildStatCard(
                            'Aktif',
                            activeCount,
                            Icons.play_circle_fill_rounded,
                            const Color(0xFF16A36A),
                          ),
                          buildStatCard(
                            'Selesai',
                            completedCount,
                            Icons.check_circle_rounded,
                            const Color(0xFF8B5CF6),
                          ),
                          buildStatCard(
                            'Draft',
                            draftCount,
                            Icons.edit_note_rounded,
                            const Color(0xFFF59E0B),
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Daftar Pemilihan',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF263445),
                              ),
                            ),
                          ),
                          Text(
                            '${visibleElections.length} pemilihan',
                            style: const TextStyle(
                              color: Color(0xFF8492A6),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 13),
                      buildSearchField(),
                      const SizedBox(height: 17),
                      if (visibleElections.isEmpty)
                        SizedBox(height: 300, child: buildEmptyState())
                      else if (isWide)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: visibleElections.length,
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 520,
                                mainAxisExtent: 340,
                                crossAxisSpacing: 15,
                                mainAxisSpacing: 15,
                              ),
                          itemBuilder: (context, index) {
                            return buildElectionCard(
                              Map<String, dynamic>.from(
                                visibleElections[index],
                              ),
                            );
                          },
                        )
                      else
                        ...visibleElections.map(
                          (item) => buildElectionCard(
                            Map<String, dynamic>.from(item),
                          ),
                        ),
                      const SizedBox(height: 90),
                    ],
                  );
                },
              ),
            ),
          if (isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.20),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
