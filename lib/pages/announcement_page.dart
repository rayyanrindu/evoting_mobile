import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/api_service.dart';

class AnnouncementPage extends StatefulWidget {
  final String token;
  final Map<String, dynamic> user;

  const AnnouncementPage({super.key, required this.token, required this.user});

  @override
  State<AnnouncementPage> createState() => _AnnouncementPageState();
}

class _AnnouncementPageState extends State<AnnouncementPage> {
  static const Color primaryColor = Color(0xFF245B91);
  static Color get backgroundColor => AppTheme.pageBackground;
  static const Color textColor = Color(0xFF26364A);
  static const Color mutedColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFC5D0DE);
  static const Color lightBlue = Color(0xFFEAF1F8);

  List<dynamic> announcements = [];
  bool isLoading = true;
  String searchQuery = '';

  bool get isAdmin => widget.user['role'] == 'admin';

  List<dynamic> get filteredAnnouncements {
    if (searchQuery.trim().isEmpty) return announcements;

    return announcements.where((item) {
      final title = item['title']?.toString().toLowerCase() ?? '';
      final content = item['content']?.toString().toLowerCase() ?? '';
      final query = searchQuery.toLowerCase();

      return title.contains(query) || content.contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    loadAnnouncements();
  }

  Future<void> loadAnnouncements() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      final result = await ApiService.getAnnouncements(token: widget.token);

      if (!mounted) return;

      setState(() {
        announcements = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat pengumuman: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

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

  Future<void> showAnnouncementDialog({
    int? announcementId,
    String? oldTitle,
    String? oldContent,
  }) async {
    final titleController = TextEditingController(text: oldTitle ?? '');
    final contentController = TextEditingController(text: oldContent ?? '');
    final isEdit = announcementId != null;

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          bool isSaving = false;

          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: borderColor),
                ),
                title: Row(
                  children: [
                    Icon(
                      isEdit ? Icons.edit_note_rounded : Icons.campaign_rounded,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isEdit ? 'Edit Pengumuman' : 'Pengumuman Baru',
                        style: const TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                content: SingleChildScrollView(
                  child: SizedBox(
                    width: 400,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: titleController,
                          maxLength: 100,
                          decoration: InputDecoration(
                            labelText: 'Judul Pengumuman',
                            hintText: 'Masukkan judul',
                            prefixIcon: const Icon(
                              Icons.title_rounded,
                              color: primaryColor,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF5F7FA),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: contentController,
                          maxLines: 5,
                          maxLength: 2000,
                          decoration: InputDecoration(
                            labelText: 'Isi Pengumuman',
                            hintText: 'Tuliskan informasi pengumuman...',
                            alignLabelWithHint: true,
                            prefixIcon: const Icon(
                              Icons.description_outlined,
                              color: primaryColor,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF5F7FA),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSaving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: isSaving
                        ? null
                        : () async {
                            final title = titleController.text.trim();
                            final content = contentController.text.trim();

                            if (title.isEmpty || content.isEmpty) {
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                const SnackBar(
                                  content: Text('Judul dan isi wajib diisi'),
                                ),
                              );
                              return;
                            }

                            setDialogState(() {
                              isSaving = true;
                            });

                            try {
                              if (isEdit) {
                                await ApiService.updateAnnouncement(
                                  token: widget.token,
                                  announcementId: announcementId,
                                  title: title,
                                  content: content,
                                );
                              } else {
                                await ApiService.createAnnouncement(
                                  token: widget.token,
                                  title: title,
                                  content: content,
                                );
                              }

                              if (!mounted || !dialogContext.mounted) return;

                              Navigator.pop(dialogContext);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEdit
                                        ? 'Pengumuman berhasil diperbarui'
                                        : 'Pengumuman berhasil ditambahkan',
                                  ),
                                  backgroundColor: Colors.green.shade700,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );

                              await loadAnnouncements();
                            } catch (e) {
                              if (!dialogContext.mounted) return;

                              setDialogState(() {
                                isSaving = false;
                              });

                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                SnackBar(
                                  content: Text('Gagal menyimpan: $e'),
                                  backgroundColor: Colors.red.shade700,
                                ),
                              );
                            }
                          },
                    icon: isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(isEdit ? 'Simpan' : 'Publikasikan'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      titleController.dispose();
      contentController.dispose();
    }
  }

  Future<void> deleteAnnouncement(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: borderColor),
          ),
          title: const Text(
            'Hapus Pengumuman?',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Pengumuman yang dihapus tidak dapat dikembalikan.',
            style: TextStyle(color: mutedColor),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await ApiService.deleteAnnouncement(
        token: widget.token,
        announcementId: id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Pengumuman berhasil dihapus'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );

      await loadAnnouncements();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus pengumuman: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void showAnnouncementDetail(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: borderColor),
          ),
          title: Row(
            children: [
              const Icon(Icons.campaign_rounded, color: primaryColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item['title']?.toString() ?? 'Tanpa Judul',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 420,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item['content']?.toString() ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.7,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(color: borderColor),
                  const SizedBox(height: 8),
                  detailInfo(
                    Icons.person_outline,
                    'Dibuat oleh',
                    item['author_name']?.toString() ?? '-',
                  ),
                  const SizedBox(height: 10),
                  detailInfo(
                    Icons.calendar_month_outlined,
                    'Tanggal',
                    formatDate(item['created_at']),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Widget detailInfo(IconData icon, String label, String value) {
    return Row(
      children: [
        const SizedBox(width: 0),
        Icon(icon, color: primaryColor, size: 19),
        const SizedBox(width: 9),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, color: mutedColor),
          ),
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
          colors: [Color(0xFF173D63), Color(0xFF245B91), Color(0xFF3D7FB5)],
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
              Icons.campaign_rounded,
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
                      Icons.notifications_active_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'INFORMASI TERKINI',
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
                'Pusat Pengumuman',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isAdmin
                    ? 'Kelola dan bagikan informasi kepada seluruh pemilih.'
                    : 'Temukan informasi terbaru seputar kegiatan pemilihan.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(
                    Icons.article_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${announcements.length} Pengumuman tersedia',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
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

  Widget buildSearch() {
    return TextField(
      onChanged: (value) {
        setState(() {
          searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Cari judul atau isi pengumuman...',
        hintStyle: const TextStyle(color: mutedColor, fontSize: 12),
        prefixIcon: const Icon(Icons.search_rounded, color: primaryColor),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  setState(() {
                    searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
    );
  }

  Widget buildAnnouncementCard(Map<String, dynamic> item, int index) {
    final id = int.tryParse(item['id']?.toString() ?? '') ?? 0;

    final colors = [
      primaryColor,
      const Color(0xFF8065B5),
      const Color(0xFF16866F),
      const Color(0xFFD88936),
      const Color(0xFFD45E83),
    ];

    final color = colors[index % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF26364A).withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showAnnouncementDetail(item),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.campaign_rounded, color: color, size: 25),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title']?.toString() ?? 'Tanpa Judul',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Oleh ${item['author_name'] ?? '-'}',
                          style: const TextStyle(
                            color: mutedColor,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isAdmin)
                    PopupMenuButton<String>(
                      tooltip: 'Pilihan',
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: mutedColor,
                      ),
                      onSelected: (value) {
                        if (value == 'edit') {
                          showAnnouncementDialog(
                            announcementId: id,
                            oldTitle: item['title']?.toString(),
                            oldContent: item['content']?.toString(),
                          );
                        } else if (value == 'delete') {
                          deleteAnnouncement(id);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 19,
                                color: primaryColor,
                              ),
                              SizedBox(width: 9),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 19,
                              ),
                              SizedBox(width: 9),
                              Text(
                                'Hapus',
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
                item['content']?.toString() ?? '',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: mutedColor,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 15),
              const Divider(height: 1, color: borderColor),
              const SizedBox(height: 12),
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
                      formatDate(item['created_at']),
                      style: const TextStyle(color: mutedColor, fontSize: 10),
                    ),
                  ),
                  const Text(
                    'Baca selengkapnya',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 11,
                    color: primaryColor,
                  ),
                ],
              ),
            ],
          ),
        ),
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
              Icons.campaign_outlined,
              size: 65,
              color: primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'Belum Ada Pengumuman',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 35),
          child: Text(
            isAdmin
                ? 'Silakan tambahkan pengumuman baru untuk memberikan informasi kepada pemilih.'
                : 'Belum ada informasi yang tersedia saat ini.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: mutedColor,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ),
        if (isAdmin) ...[
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: showAnnouncementDialog,
              icon: const Icon(Icons.add),
              label: const Text('Buat Pengumuman'),
            ),
          ),
        ],
      ],
    );
  }

  Widget buildNoSearchResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off_rounded, size: 45, color: mutedColor),
          SizedBox(height: 10),
          Text(
            'Pengumuman tidak ditemukan.',
            style: TextStyle(color: mutedColor, fontSize: 13),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedAnnouncements = filteredAnnouncements;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Pengumuman',
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        backgroundColor: Colors.white,
        foregroundColor: textColor,
        elevation: 0,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadAnnouncements,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: showAnnouncementDialog,
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah'),
            )
          : null,
      body: Column(
        children: [
          buildHeader(),
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  )
                : RefreshIndicator(
                    color: primaryColor,
                    onRefresh: loadAnnouncements,
                    child: announcements.isEmpty
                        ? buildEmptyState()
                        : ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 90),
                            children: [
                              buildSearch(),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Daftar Pengumuman',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${displayedAnnouncements.length} Informasi',
                                    style: const TextStyle(
                                      color: primaryColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),
                              if (displayedAnnouncements.isEmpty)
                                buildNoSearchResult()
                              else
                                ...displayedAnnouncements.asMap().entries.map(
                                  (entry) => buildAnnouncementCard(
                                    Map<String, dynamic>.from(entry.value),
                                    entry.key,
                                  ),
                                ),
                            ],
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
