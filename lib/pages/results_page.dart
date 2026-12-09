import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../app_theme.dart';
import '../services/api_service.dart';

class ResultsPage extends StatefulWidget {
  final String token;
  final int electionId;
  final String electionTitle;

  const ResultsPage({
    super.key,
    required this.token,
    required this.electionId,
    required this.electionTitle,
  });

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  static Color get backgroundColor => AppTheme.pageBackground;
  static const Color primaryColor = Color(0xFF245B91);
  static const Color textColor = Color(0xFF26364A);
  static const Color mutedColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFC5D0DE);
  static const Color lightBlue = Color(0xFFEAF1F8);

  bool isLoading = true;
  bool isExporting = false;
  String? errorMessage;
  List<dynamic> results = [];

  final List<Color> chartColors = const [
    Color(0xFF1769AA),
    Color(0xFFFF9F43),
    Color(0xFF16A085),
    Color(0xFF8E6AC8),
    Color(0xFFE05D8A),
    Color(0xFF27A9C7),
    Color(0xFF5271B8),
    Color(0xFFE6B422),
  ];

  int get totalVotes {
    return results.fold<int>(0, (total, item) => total + getVotes(item));
  }

  int get totalCandidates => results.length;

  int getVotes(dynamic candidate) {
    return int.tryParse(candidate['total_votes']?.toString() ?? '0') ?? 0;
  }

  Color getCandidateColor(int index) {
    return chartColors[index % chartColors.length];
  }

  String getCandidateName(dynamic candidate) {
    return candidate['candidate_name']?.toString() ?? 'Kandidat';
  }

  @override
  void initState() {
    super.initState();
    loadResults();
  }

  Future<void> loadResults() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.getVotingResults(
        token: widget.token,
        electionId: widget.electionId,
      );

      if (response['status'] != 'success') {
        throw Exception(response['message'] ?? 'Gagal mengambil hasil voting');
      }

      final data = response['data'];

      if (!mounted) return;

      setState(() {
        results = data is List ? data : [];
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

  double getPercentage(dynamic votes) {
    final count = int.tryParse(votes.toString()) ?? 0;

    if (totalVotes == 0) return 0;

    return count / totalVotes * 100;
  }

  BoxDecoration cardDecoration({double radius = 19}) {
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
          colors: [Color(0xFF123F72), Color(0xFF1769AA), Color(0xFF2695D8)],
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
              Icons.analytics_rounded,
              size: 115,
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
                      Icons.bar_chart_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'HASIL PEMILIHAN',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Hasil Voting',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.electionTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pantau perolehan suara setiap kandidat secara ringkas.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'ID Pemilihan: ${widget.electionId}',
                    style: const TextStyle(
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

  Widget buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 15),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 11, color: mutedColor)),
        ],
      ),
    );
  }

  Widget buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: buildStatCard(
            title: 'Total Suara',
            value: totalVotes.toString(),
            icon: Icons.how_to_vote_rounded,
            color: primaryColor,
            background: lightBlue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: buildStatCard(
            title: 'Jumlah Kandidat',
            value: totalCandidates.toString(),
            icon: Icons.people_alt_rounded,
            color: const Color(0xFF8E6AC8),
            background: const Color(0xFFF1ECFA),
          ),
        ),
      ],
    );
  }

  Widget buildSectionTitle(String title, String subtitle, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: lightBlue,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Icon(icon, color: primaryColor, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: mutedColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildPieChart() {
    if (results.isEmpty || totalVotes == 0) {
      return const SizedBox(
        height: 230,
        child: Center(
          child: Text(
            'Belum ada suara untuk ditampilkan.',
            style: TextStyle(color: mutedColor),
          ),
        ),
      );
    }

    final sections = results.asMap().entries.map((entry) {
      final index = entry.key;
      final votes = getVotes(entry.value);
      final percentage = getPercentage(votes);

      return PieChartSectionData(
        color: getCandidateColor(index),
        value: votes.toDouble(),
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 75,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return SizedBox(
      height: 235,
      child: PieChart(
        PieChartData(
          sections: sections,
          centerSpaceRadius: 48,
          sectionsSpace: 3,
          pieTouchData: PieTouchData(enabled: true),
        ),
      ),
    );
  }

  Widget buildLegend() {
    return Column(
      children: results.asMap().entries.map((entry) {
        final index = entry.key;
        final candidate = entry.value;
        final votes = getVotes(candidate);
        final percentage = getPercentage(votes);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: getCandidateColor(index),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  getCandidateName(candidate),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              Text(
                '$votes suara',
                style: const TextStyle(fontSize: 11, color: mutedColor),
              ),
              const SizedBox(width: 9),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: getCandidateColor(index),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget buildPieChartCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: cardDecoration(),
      child: Column(
        children: [
          buildPieChart(),
          if (results.isNotEmpty) ...[
            Divider(height: 25, color: borderColor),
            buildLegend(),
          ],
        ],
      ),
    );
  }

  Widget buildBarChart() {
    if (results.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: Text(
            'Belum ada data kandidat.',
            style: TextStyle(color: mutedColor),
          ),
        ),
      );
    }

    final maxVotes = results.fold<int>(0, (maxValue, candidate) {
      final votes = getVotes(candidate);
      return votes > maxValue ? votes : maxValue;
    });

    final groups = results.asMap().entries.map((entry) {
      final index = entry.key;
      final votes = getVotes(entry.value);

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: votes.toDouble(),
            color: getCandidateColor(index),
            width: 25,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
          ),
        ],
      );
    }).toList();

    return SizedBox(
      height: 280,
      child: BarChart(
        BarChartData(
          maxY: maxVotes == 0 ? 1 : maxVotes * 1.25,
          minY: 0,
          alignment: BarChartAlignment.spaceAround,
          barGroups: groups,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxVotes > 5
                ? (maxVotes / 5).ceilToDouble()
                : 1,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: borderColor.withValues(alpha: 0.65),
                strokeWidth: 1,
              );
            },
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 38,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 10, color: mutedColor),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 38,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();

                  if (index < 0 || index >= results.length) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(top: 9),
                    child: Text(
                      'K${index + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final candidate = results[group.x];

                return BarTooltipItem(
                  '${getCandidateName(candidate)}\n${rod.toY.toInt()} suara',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBarChartCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
      decoration: cardDecoration(),
      child: buildBarChart(),
    );
  }

  Widget buildCandidateResultCard(dynamic candidate, int index) {
    final votes = getVotes(candidate);
    final percentage = getPercentage(votes);
    final color = getCandidateColor(index);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(radius: 17),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: color,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  getCandidateName(candidate),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: textColor,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$votes suara',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: const TextStyle(color: mutedColor, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 10,
              backgroundColor: const Color(0xFFE6EBF1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> exportPdf() async {
    if (isExporting) return;

    setState(() {
      isExporting = true;
    });

    try {
      final pdf = pw.Document();
      final pdfRows = <List<String>>[];

      for (int i = 0; i < results.length; i++) {
        final candidate = results[i];
        final votes = getVotes(candidate);
        final percentage = getPercentage(votes);

        pdfRows.add([
          '${i + 1}',
          getCandidateName(candidate),
          votes.toString(),
          '${percentage.toStringAsFixed(1)}%',
        ]);
      }

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(35),
          build: (context) => [
            pw.Center(
              child: pw.Text(
                'LAPORAN HASIL E-VOTING',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Text(
                'Laporan Perolehan Suara Pemilihan',
                style: const pw.TextStyle(fontSize: 12),
              ),
            ),
            pw.SizedBox(height: 25),
            pw.Text(
              'Informasi Pemilihan',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            pw.Text('Nama Pemilihan: ${widget.electionTitle}'),
            pw.Text('ID Pemilihan: ${widget.electionId}'),
            pw.Text('Total Suara Masuk: $totalVotes'),
            pw.Text(
              'Tanggal Laporan: ${DateTime.now().toString().substring(0, 19)}',
            ),
            pw.SizedBox(height: 25),
            pw.Text(
              'Perolehan Suara Kandidat',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 12),
            if (pdfRows.isEmpty)
              pw.Text('Belum ada data hasil voting.')
            else
              pw.TableHelper.fromTextArray(
                headers: ['No', 'Nama Kandidat', 'Jumlah Suara', 'Persentase'],
                data: pdfRows,
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                  fontSize: 10,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.blue800,
                ),
                cellStyle: const pw.TextStyle(fontSize: 10),
                cellAlignment: pw.Alignment.center,
                cellAlignments: {1: pw.Alignment.centerLeft},
                border: pw.TableBorder.all(
                  color: PdfColors.grey400,
                  width: 0.5,
                ),
                cellPadding: const pw.EdgeInsets.all(8),
              ),
            pw.SizedBox(height: 25),
            pw.Text(
              'Catatan:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'Persentase dihitung berdasarkan jumlah suara yang masuk. '
              'Laporan ini dibuat secara otomatis oleh Sistem E-Voting.',
              style: const pw.TextStyle(fontSize: 10),
            ),
            pw.SizedBox(height: 35),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'E-Voting System',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      );

      final pdfBytes = await pdf.save();

      await Printing.layoutPdf(
        onLayout: (format) async => pdfBytes,
        name: 'Laporan_Hasil_Voting_${widget.electionId}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat PDF: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isExporting = false;
        });
      }
    }
  }

  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: lightBlue,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: borderColor),
              ),
              child: const Icon(
                Icons.bar_chart_rounded,
                size: 65,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Belum Ada Hasil Voting',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Data perolehan suara akan ditampilkan setelah ada suara masuk.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedColor, height: 1.5),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: loadResults,
              icon: const Icon(Icons.refresh),
              label: const Text('Muat Ulang'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryColor,
                side: const BorderSide(color: primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: cardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 60,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 15),
              const Text(
                'Gagal Memuat Hasil',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage ?? 'Terjadi kesalahan',
                textAlign: TextAlign.center,
                style: const TextStyle(color: mutedColor),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: loadResults,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Hasil Pemilihan',
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        backgroundColor: Colors.white,
        foregroundColor: textColor,
        elevation: 0,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadResults,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
          ),
          IconButton(
            onPressed: isLoading || isExporting ? null : exportPdf,
            icon: isExporting
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_rounded),
            tooltip: 'Export PDF',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : errorMessage != null
          ? buildErrorState()
          : results.isEmpty
          ? buildEmptyState()
          : RefreshIndicator(
              onRefresh: loadResults,
              color: primaryColor,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 25),
                children: [
                  buildHeader(),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildStatistics(),
                        const SizedBox(height: 26),
                        buildSectionTitle(
                          'Persentase Suara',
                          'Distribusi suara setiap kandidat',
                          Icons.pie_chart_rounded,
                        ),
                        const SizedBox(height: 14),
                        buildPieChartCard(),
                        const SizedBox(height: 26),
                        buildSectionTitle(
                          'Grafik Jumlah Suara',
                          'Perbandingan suara antar kandidat',
                          Icons.bar_chart_rounded,
                        ),
                        const SizedBox(height: 14),
                        buildBarChartCard(),
                        const SizedBox(height: 26),
                        buildSectionTitle(
                          'Detail Perolehan Suara',
                          'Rincian hasil masing-masing kandidat',
                          Icons.people_alt_rounded,
                        ),
                        const SizedBox(height: 14),
                        ...results.asMap().entries.map(
                          (entry) =>
                              buildCandidateResultCard(entry.value, entry.key),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: lightBlue,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: borderColor),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: primaryColor,
                                size: 19,
                              ),
                              SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  'Persentase dihitung berdasarkan '
                                  'total suara yang masuk.',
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
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: isExporting ? null : exportPdf,
                            icon: const Icon(Icons.picture_as_pdf_rounded),
                            label: Text(
                              isExporting
                                  ? 'Membuat PDF...'
                                  : 'Export Hasil ke PDF',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
