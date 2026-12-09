import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/api_service.dart';

class VotingPage extends StatefulWidget {
  final String token;
  final int electionId;
  final String electionTitle;

  const VotingPage({
    super.key,
    required this.token,
    required this.electionId,
    required this.electionTitle,
  });

  @override
  State<VotingPage> createState() => _VotingPageState();
}

class _VotingPageState extends State<VotingPage> {
  List<dynamic> candidates = [];
  bool isLoading = true;
  bool isVoting = false;
  int? selectedCandidateId;

  final List<Color> candidateColors = [
    const Color(0xFF245B91),
    const Color(0xFF7956B3),
    const Color(0xFF168B78),
    const Color(0xFFD88935),
    const Color(0xFFD45D83),
    const Color(0xFF5271B8),
  ];

  @override
  void initState() {
    super.initState();
    loadCandidates();
  }

  Future<void> loadCandidates() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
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
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Gagal mengambil kandidat: $e');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF26364A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Color getCandidateColor(int index) {
    return candidateColors[index % candidateColors.length];
  }

  Future<void> confirmVote() async {
    if (selectedCandidateId == null) {
      showMessage('Silakan pilih kandidat terlebih dahulu');
      return;
    }

    final candidate = candidates.firstWhere(
      (item) => int.parse(item['id'].toString()) == selectedCandidateId,
    );

    final candidateName = candidate['name']?.toString() ?? 'Kandidat';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(
          Icons.how_to_vote_rounded,
          color: Color(0xFF245B91),
          size: 45,
        ),
        title: const Text(
          'Konfirmasi Pilihan',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF26364A),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Apakah kamu yakin ingin memberikan suara kepada:',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1F8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFC5D0DE)),
              ),
              child: Text(
                candidateName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: Color(0xFF245B91),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Suara yang sudah dikirim tidak dapat diubah.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFFD94848)),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF245B91),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Ya, Pilih'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await submitVote();
    }
  }

  Future<void> submitVote() async {
    if (selectedCandidateId == null || isVoting) return;

    setState(() {
      isVoting = true;
    });

    try {
      final response = await ApiService.castVote(
        token: widget.token,
        electionId: widget.electionId,
        candidateId: selectedCandidateId!,
      );

      if (!mounted) return;

      setState(() {
        isVoting = false;
      });

      if (response['status'] == 'success') {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            icon: const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF168B78),
              size: 65,
            ),
            title: const Text(
              'Voting Berhasil!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF26364A),
                fontWeight: FontWeight.bold,
              ),
            ),
            content: const Text(
              'Terima kasih. Suara kamu berhasil disimpan. '
              'Partisipasimu sangat berarti.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF245B91),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.pop(context, true);
                },
                child: const Text('Selesai'),
              ),
            ],
          ),
        );
      } else {
        showMessage(
          response['message']?.toString() ?? 'Voting gagal dilakukan',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isVoting = false;
      });

      showMessage('Terjadi kesalahan: $e');
    }
  }

  Widget buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 260;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(compact ? 14 : 22),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF193F67), Color(0xFF245B91), Color(0xFF3D7FB5)],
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
                right: -12,
                top: -18,
                child: Icon(
                  Icons.how_to_vote_rounded,
                  size: compact ? 75 : 115,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 5 : 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          color: Colors.white,
                          size: compact ? 13 : 15,
                        ),
                        SizedBox(width: compact ? 4 : 7),
                        Text(
                          compact ? 'PEMILIHAN' : 'PEMILIHAN DIGITAL',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 9 : 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: compact ? 0 : 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Gunakan Hak Suaramu!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 19 : 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.electionTitle,
                    softWrap: true,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'Pilih satu kandidat terbaik menurut pilihanmu.',
                    softWrap: true,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 7,
                    children: [
                      const Icon(
                        Icons.people_alt_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      Text(
                        '${candidates.length} Kandidat tersedia',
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
      },
    );
  }

  Widget buildCandidateCard(dynamic candidate, int index) {
    final candidateId = int.parse(candidate['id'].toString());
    final isSelected = selectedCandidateId == candidateId;

    final name = candidate['name']?.toString() ?? 'Tanpa Nama';
    final vision = candidate['vision']?.toString() ?? 'Belum ada visi';
    final mission = candidate['mission']?.toString() ?? 'Belum ada misi';

    final photoUrl = candidate['photo_url']?.toString() ?? '';
    final color = getCandidateColor(index);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 260;
        final padding = compact ? 10.0 : 17.0;

        // FOTO KANDIDAT
        final avatar = Container(
          width: 65,
          height: 65,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: photoUrl.isNotEmpty
              ? Image.network(
                  photoUrl,
                  width: 65,
                  height: 65,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }

                    return const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint('Gagal memuat foto kandidat: $photoUrl');
                    debugPrint('Error foto: $error');

                    return Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    );
                  },
                )
              : Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
        );

        final candidateInfo = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'KANDIDAT ${index + 1}',
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              name,
              softWrap: true,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF26364A),
              ),
            ),
          ],
        );

        final selectionIcon = Icon(
          isSelected
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          color: isSelected ? color : const Color(0xFF9AA8B8),
          size: 27,
        );

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? color : const Color(0xFFC5D0DE),
              width: isSelected ? 2 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? color.withValues(alpha: 0.15)
                    : const Color(0xFF52647A).withValues(alpha: 0.09),
                blurRadius: isSelected ? 16 : 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: isVoting
                ? null
                : () {
                    setState(() {
                      selectedCandidateId = candidateId;
                    });
                  },
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (compact) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        avatar,
                        const SizedBox(height: 10),
                        candidateInfo,
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: selectionIcon,
                        ),
                      ],
                    ),
                  ] else ...[
                    Row(
                      children: [
                        avatar,
                        const SizedBox(width: 13),
                        Expanded(child: candidateInfo),
                        const SizedBox(width: 8),
                        selectionIcon,
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),

                  // VISI
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5FA),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: const Color(0xFFDCE4EE)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 7,
                          children: [
                            Icon(
                              Icons.visibility_rounded,
                              color: color,
                              size: 17,
                            ),
                            const Text(
                              'Visi',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF26364A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          vision,
                          softWrap: true,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // MISI
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5E9),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: const Color(0xFFF0DFC9)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 7,
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              color: Color(0xFFD88935),
                              size: 17,
                            ),
                            Text(
                              'Misi',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF26364A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          mission,
                          softWrap: true,
                          style: const TextStyle(
                            color: Color(0xFF665C50),
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (isSelected) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 7,
                        children: [
                          Icon(Icons.check_circle, color: color, size: 16),
                          Text(
                            'Kandidat dipilih',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildBottomButton() {
    final hasSelection = selectedCandidateId != null;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFC5D0DE), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF52647A).withValues(alpha: 0.10),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  color: Color(0xFF168B78),
                  size: 17,
                ),
                SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Pilihanmu dijaga dan diproses secara aman.',
                    softWrap: true,
                    style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 53,
              child: ElevatedButton.icon(
                onPressed: isVoting ? null : confirmVote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: hasSelection
                      ? const Color(0xFF245B91)
                      : const Color(0xFF9AA8B8),
                  disabledBackgroundColor: const Color(0xFF9AA8B8),
                  foregroundColor: Colors.white,
                  elevation: hasSelection ? 3 : 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                icon: isVoting
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.how_to_vote_rounded),
                label: Text(
                  isVoting ? 'Mengirim Suara...' : 'Kirim Suara',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF245B91)),
      );
    }

    if (candidates.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1F8),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: const Color(0xFFC5D0DE)),
                ),
                child: const Icon(
                  Icons.people_outline_rounded,
                  size: 65,
                  color: Color(0xFF245B91),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Belum Ada Kandidat',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF26364A),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Belum ada kandidat yang tersedia pada pemilihan ini.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), height: 1.5),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: loadCandidates,
                icon: const Icon(Icons.refresh),
                label: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: const Color(0xFF245B91),
            onRefresh: loadCandidates,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              children: [
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 260;

                    const title = Text(
                      'Daftar Kandidat',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF26364A),
                      ),
                    );

                    final count = Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF1F8),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFC5D0DE)),
                      ),
                      child: Text(
                        '${candidates.length} Kandidat',
                        style: const TextStyle(
                          color: Color(0xFF245B91),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    );

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [title, const SizedBox(height: 8), count],
                      );
                    }

                    return Row(
                      children: [
                        const Expanded(child: title),
                        const SizedBox(width: 8),
                        count,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 7),
                const Text(
                  'Tekan kartu kandidat untuk menentukan pilihanmu.',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                ),
                const SizedBox(height: 18),
                ...candidates.asMap().entries.map(
                  (entry) => buildCandidateCard(entry.value, entry.key),
                ),
              ],
            ),
          ),
        ),
        buildBottomButton(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        title: const Text(
          'Pemungutan Suara',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF26364A),
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF26364A),
        surfaceTintColor: Colors.white,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFC5D0DE)),
        ),
      ),
      body: Column(
        children: [
          buildHeader(),
          Expanded(child: buildContent()),
        ],
      ),
    );
  }
}
