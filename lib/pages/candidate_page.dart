import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_theme.dart';
import '../services/api_service.dart';
import 'add_candidate_page.dart';

class CandidatePage extends StatefulWidget {
  final String token;
  final int electionId;
  final String electionTitle;
  final bool isAdmin;

  const CandidatePage({
    super.key,
    required this.token,
    required this.electionId,
    required this.electionTitle,
    required this.isAdmin,
  });

  @override
  State<CandidatePage> createState() => _CandidatePageState();
}

class _CandidatePageState extends State<CandidatePage> {
  List<dynamic> candidates = [];

  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';

  final ImagePicker imagePicker = ImagePicker();

  final List<Color> candidateColors = const [
    Color(0xFF2385C5),
    Color(0xFF8B5CF6),
    Color(0xFF16A36A),
    Color(0xFFEA8B32),
    Color(0xFFE45D8A),
    Color(0xFF0891B2),
  ];

  static const Color primaryColor = Color(0xFF1769AA);
  static const Color textColor = Color(0xFF263445);
  static const Color mutedColor = Color(0xFF8492A6);
  static Color get backgroundColor => AppTheme.pageBackground;

  @override
  void initState() {
    super.initState();
    loadCandidates();
  }

  @override
  void dispose() {
    super.dispose();
  }

  List<dynamic> get filteredCandidates {
    if (searchQuery.trim().isEmpty) {
      return candidates;
    }

    return candidates.where((candidate) {
      final name = (candidate['name'] ?? '').toString().toLowerCase();

      return name.contains(searchQuery.toLowerCase());
    }).toList();
  }

  Color candidateColor(int index) {
    return candidateColors[index % candidateColors.length];
  }

  // ==========================================
  // URL FOTO KANDIDAT
  // ==========================================

  String? getPhotoUrl(Map<String, dynamic> candidate) {
    try {
      final photoName = candidate['photo']?.toString().trim();
      final photoUrl = candidate['photo_url']?.toString().trim();

      if ((photoName == null || photoName.isEmpty) &&
          (photoUrl == null || photoUrl.isEmpty)) {
        return null;
      }

      final apiUri = Uri.parse(ApiService.baseUrl);

      String filename;

      if (photoName != null && photoName.isNotEmpty) {
        filename = photoName;
      } else {
        final parsedUrl = Uri.tryParse(photoUrl!);

        if (parsedUrl == null || parsedUrl.pathSegments.isEmpty) {
          return null;
        }

        filename = parsedUrl.pathSegments.last;
      }

      if (filename.isEmpty) return null;

      return Uri(
        scheme: apiUri.scheme,
        host: apiUri.host,
        port: apiUri.hasPort ? apiUri.port : null,
        pathSegments: ['api', 'uploads', 'candidates', filename],
      ).toString();
    } catch (e) {
      debugPrint('Gagal membuat URL foto kandidat: $e');
      return null;
    }
  }

  // ==========================================
  // MEMUAT DATA KANDIDAT
  // ==========================================

  Future<void> loadCandidates() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getCandidates(
        token: widget.token,
        electionId: widget.electionId,
      );

      if (!mounted) return;

      setState(() {
        candidates = result;
        isLoading = false;
      });

      for (final item in result) {
        final candidate = Map<String, dynamic>.from(item);
        debugPrint(
          'Kandidat: ${candidate['name']} | '
          'Foto: ${getPhotoUrl(candidate)}',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  // ==========================================
  // PESAN
  // ==========================================

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? const Color(0xFFDC3545)
            : const Color(0xFF16A36A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ==========================================
  // TAMBAH KANDIDAT
  // ==========================================

  Future<void> openAddCandidate() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddCandidatePage(
          token: widget.token,
          electionId: widget.electionId,
          electionTitle: widget.electionTitle,
        ),
      ),
    );

    if (result == true && mounted) {
      await loadCandidates();
    }
  }

  // ==========================================
  // UPLOAD FOTO KANDIDAT
  // ==========================================

  Future<void> uploadCandidatePhoto(Map<String, dynamic> candidate) async {
    try {
      final selectedImage = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (selectedImage == null || !mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 18),
                Expanded(child: Text('Mengunggah foto kandidat...')),
              ],
            ),
          );
        },
      );

      try {
        await ApiService.uploadCandidatePhoto(
          token: widget.token,
          candidateId: int.parse(candidate['id'].toString()),
          imageFile: selectedImage,
        );

        if (!mounted) return;

        Navigator.of(context, rootNavigator: true).pop();

        showMessage('Foto kandidat berhasil diunggah');

        await loadCandidates();
      } catch (e) {
        if (!mounted) return;

        Navigator.of(context, rootNavigator: true).pop();

        showMessage(
          e.toString().replaceFirst('Exception: ', ''),
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage('Gagal memilih foto: $e', isError: true);
    }
  }

  // ==========================================
  // HAPUS FOTO KANDIDAT
  // ==========================================

  Future<void> deleteCandidatePhoto(Map<String, dynamic> candidate) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Foto?'),
          content: const Text(
            'Apakah kamu yakin ingin menghapus foto kandidat ini?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus Foto'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await ApiService.deleteCandidatePhoto(
        token: widget.token,
        candidateId: int.parse(candidate['id'].toString()),
      );

      if (!mounted) return;

      showMessage('Foto kandidat berhasil dihapus');

      await loadCandidates();
    } catch (e) {
      if (!mounted) return;

      showMessage(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  // ==========================================
  // EDIT KANDIDAT
  // ==========================================

  Future<void> editCandidate(Map<String, dynamic> candidate) async {
    final nameController = TextEditingController(
      text: candidate['name']?.toString() ?? '',
    );

    final visionController = TextEditingController(
      text: candidate['vision']?.toString() ?? '',
    );

    final missionController = TextEditingController(
      text: candidate['mission']?.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        bool isSaving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Row(
                children: [
                  Icon(Icons.edit_note_rounded, color: primaryColor),
                  SizedBox(width: 10),
                  Text('Edit Kandidat'),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Kandidat',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama kandidat wajib diisi';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: visionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Visi',
                          prefixIcon: Icon(Icons.visibility_outlined),
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: missionController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Misi',
                          prefixIcon: Icon(Icons.flag_outlined),
                          alignLabelWithHint: true,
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
                      : () {
                          Navigator.pop(dialogContext, false);
                        },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          try {
                            await ApiService.updateCandidate(
                              token: widget.token,
                              candidateId: int.parse(
                                candidate['id'].toString(),
                              ),
                              name: nameController.text.trim(),
                              vision: visionController.text.trim(),
                              mission: missionController.text.trim(),
                            );

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext, true);
                          } catch (e) {
                            if (!dialogContext.mounted) return;

                            setDialogState(() {
                              isSaving = false;
                            });

                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceFirst('Exception: ', ''),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Perubahan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    visionController.dispose();
    missionController.dispose();

    if (result == true && mounted) {
      showMessage('Kandidat berhasil diperbarui');
      await loadCandidates();
    }
  }

  // ==========================================
  // HAPUS KANDIDAT
  // ==========================================

  Future<void> deleteCandidate(Map<String, dynamic> candidate) async {
    final name = candidate['name']?.toString() ?? 'Kandidat';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Hapus Kandidat?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text('Apakah kamu yakin ingin menghapus kandidat "$name"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await ApiService.deleteCandidate(
        token: widget.token,
        candidateId: int.parse(candidate['id'].toString()),
      );

      if (!mounted) return;

      showMessage('Kandidat berhasil dihapus');

      await loadCandidates();
    } catch (e) {
      if (!mounted) return;

      showMessage(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  // ==========================================
  // HEADER
  // ==========================================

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
            right: -8,
            top: -15,
            child: Icon(
              Icons.groups_rounded,
              size: 115,
              color: Colors.white.withValues(alpha: 0.14),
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
                  'DAFTAR KANDIDAT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Kenali Para Kandidat',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                widget.electionTitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 17),
              Row(
                children: [
                  const Icon(
                    Icons.people_alt_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${candidates.length} kandidat terdaftar',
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

  // ==========================================
  // FOTO KANDIDAT
  // ==========================================

  Widget buildCandidatePhoto(String? photoUrl, Color color) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 88,
        height: 100,
        color: color.withValues(alpha: 0.12),
        child: photoUrl == null || photoUrl.isEmpty
            ? Icon(Icons.person, color: color, size: 48)
            : Image.network(
                photoUrl,
                key: ValueKey(photoUrl),
                width: 88,
                height: 100,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  return Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: color,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('URL FOTO: $photoUrl');
                  debugPrint('ERROR FOTO: $error');

                  return Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: color,
                      size: 42,
                    ),
                  );
                },
              ),
      ),
    );
  }

  // ==========================================
  // KARTU KANDIDAT
  // ==========================================

  Widget buildCandidateCard(Map<String, dynamic> candidate, int index) {
    final name = candidate['name']?.toString() ?? 'Tanpa Nama';

    final vision = candidate['vision']?.toString() ?? '-';

    final mission = candidate['mission']?.toString() ?? '-';

    final color = candidateColor(index);
    final photoUrl = getPhotoUrl(candidate);

    return Container(
      margin: const EdgeInsets.only(bottom: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFC5D0DE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 7,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildCandidatePhoto(photoUrl, color),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'KANDIDAT NOMOR ${index + 1}',
                            style: TextStyle(
                              color: color,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 7),
                          if (widget.isAdmin)
                            OutlinedButton.icon(
                              onPressed: () {
                                uploadCandidatePhoto(candidate);
                              },
                              icon: const Icon(
                                Icons.photo_camera_outlined,
                                size: 16,
                              ),
                              label: Text(
                                photoUrl == null ? 'Tambah Foto' : 'Ganti Foto',
                                style: const TextStyle(fontSize: 11),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryColor,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (widget.isAdmin)
                      PopupMenuButton<String>(
                        tooltip: 'Menu kandidat',
                        onSelected: (value) {
                          if (value == 'edit') {
                            editCandidate(candidate);
                          } else if (value == 'delete') {
                            deleteCandidate(candidate);
                          } else if (value == 'photo') {
                            uploadCandidatePhoto(candidate);
                          } else if (value == 'remove_photo') {
                            deleteCandidatePhoto(candidate);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 19),
                                SizedBox(width: 9),
                                Text('Edit Kandidat'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'photo',
                            child: Row(
                              children: [
                                Icon(Icons.photo_camera_outlined, size: 19),
                                SizedBox(width: 9),
                                Text('Pilih / Ganti Foto'),
                              ],
                            ),
                          ),
                          if (photoUrl != null)
                            const PopupMenuItem(
                              value: 'remove_photo',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.hide_image_outlined,
                                    color: Colors.orange,
                                    size: 19,
                                  ),
                                  SizedBox(width: 9),
                                  Text(
                                    'Hapus Foto',
                                    style: TextStyle(color: Colors.orange),
                                  ),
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
                                  'Hapus Kandidat',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                const Divider(color: Color(0xFFD5DEE8)),
                const SizedBox(height: 13),
                buildDetailSection(
                  'Visi Kandidat',
                  vision,
                  Icons.visibility_outlined,
                  const Color(0xFF2385C5),
                  const Color(0xFFE0F2FE),
                ),
                const SizedBox(height: 17),
                buildDetailSection(
                  'Misi Kandidat',
                  mission,
                  Icons.flag_outlined,
                  const Color(0xFF8B5CF6),
                  const Color(0xFFF3E8FF),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Icon(
                      Icons.fingerprint_rounded,
                      size: 15,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'ID Kandidat: ${candidate['id']}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DETAIL VISI DAN MISI
  // ==========================================

  Widget buildDetailSection(
    String title,
    String value,
    IconData icon,
    Color color,
    Color background,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F5FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD9E2EC)),
          ),
          child: Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 105,
              height: 105,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F3FC),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.groups_outlined,
                color: Color(0xFF2385C5),
                size: 58,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum Ada Kandidat',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.isAdmin
                  ? 'Silakan tambahkan kandidat untuk pemilihan ini.'
                  : 'Kandidat belum tersedia saat ini.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: mutedColor,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ERROR STATE
  // ==========================================

  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: Colors.redAccent,
              size: 55,
            ),
            const SizedBox(height: 15),
            const Text(
              'Gagal Memuat Kandidat',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: const TextStyle(color: mutedColor, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: loadCandidates,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final visibleCandidates = filteredCandidates;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Daftar Kandidat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: loadCandidates,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded, color: primaryColor),
          ),
          const SizedBox(width: 5),
        ],
      ),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton.extended(
              onPressed: openAddCandidate,
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              elevation: 4,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text(
                'Tambah Kandidat',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : errorMessage != null
          ? buildErrorState()
          : RefreshIndicator(
              onRefresh: loadCandidates,
              color: primaryColor,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                children: [
                  buildHeader(),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: const Color(0xFFC9D4E1)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5F2FC),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.groups_rounded,
                            color: Color(0xFF2385C5),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Total Kandidat',
                            style: TextStyle(color: mutedColor, fontSize: 12),
                          ),
                        ),
                        Text(
                          candidates.length.toString(),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 23),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Daftar Kandidat',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ),
                      Text(
                        '${visibleCandidates.length} kandidat',
                        style: const TextStyle(color: mutedColor, fontSize: 12),
                      ),
                    ],
                  ),

                  const SizedBox(height: 13),

                  TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari nama kandidat...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF2385C5),
                      ),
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
                        borderSide: const BorderSide(
                          color: Color(0xFF2385C5),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 17),

                  if (visibleCandidates.isEmpty)
                    SizedBox(height: 300, child: buildEmptyState())
                  else
                    ...visibleCandidates.map((item) {
                      final candidate = Map<String, dynamic>.from(item);

                      return buildCandidateCard(
                        candidate,
                        candidates.indexOf(item),
                      );
                    }),

                  const SizedBox(height: 90),
                ],
              ),
            ),
    );
  }
}
