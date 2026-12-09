import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/api_service.dart';

class UserManagementPage extends StatefulWidget {
  final String token;

  const UserManagementPage({super.key, required this.token});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  List<Map<String, dynamic>> users = [];

  bool isLoading = true;
  String? errorMessage;

  String searchQuery = '';
  String selectedFilter = 'Semua';

  static Color get backgroundColor => AppTheme.pageBackground;
  static const Color primaryColor = Color(0xFF245B91);
  static const Color textColor = Color(0xFF26364A);
  static const Color mutedColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFC5D0DE);
  static const Color lightBlue = Color(0xFFEAF1F8);
  static const Color successColor = Color(0xFF16866F);
  static const Color dangerColor = Color(0xFFD45D5D);
  static const Color purpleColor = Color(0xFF8064B5);

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  // ==========================================
  // DEKORASI CARD
  // ==========================================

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

  // ==========================================
  // MENGAMBIL DATA PENGGUNA
  // ==========================================

  Future<void> loadUsers() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getUsers(token: widget.token);

      if (!mounted) return;

      setState(() {
        users = List<Map<String, dynamic>>.from(result['data'] ?? []);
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

  // ==========================================
  // MENGEDIT PENGGUNA
  // ==========================================

  Future<void> editUser(Map<String, dynamic> user) async {
    final nameController = TextEditingController(
      text: user['name']?.toString() ?? '',
    );

    final emailController = TextEditingController(
      text: user['email']?.toString() ?? '',
    );

    String selectedRole = user['role']?.toString() ?? 'voter';

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Row(
                children: [
                  Icon(Icons.edit_note_rounded, color: primaryColor, size: 25),
                  SizedBox(width: 10),
                  Text(
                    'Edit Pengguna',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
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
                        decoration: InputDecoration(
                          labelText: 'Nama Lengkap',
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                          filled: true,
                          fillColor: const Color(0xFFF5F7FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(color: borderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(color: borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(
                              color: primaryColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email_outlined),
                          filled: true,
                          fillColor: const Color(0xFFF5F7FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(color: borderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(color: borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(
                              color: primaryColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email tidak boleh kosong';
                          }

                          if (!value.contains('@')) {
                            return 'Format email tidak valid';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownMenu<String>(
                        expandedInsets: EdgeInsets.zero,
                        initialSelection: selectedRole,
                        label: const Text('Role Pengguna'),
                        leadingIcon: const Icon(Icons.security_rounded),
                        inputDecorationTheme: InputDecorationTheme(
                          filled: true,
                          fillColor: const Color(0xFFF5F7FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(color: borderColor),
                          ),
                        ),
                        dropdownMenuEntries: const [
                          DropdownMenuEntry(
                            value: 'admin',
                            label: 'Administrator',
                          ),
                          DropdownMenuEntry(value: 'voter', label: 'Pemilih'),
                        ],
                        onSelected: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedRole = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: mutedColor),
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, {
                        'name': nameController.text.trim(),
                        'email': emailController.text.trim(),
                        'role': selectedRole,
                      });
                    }
                  },
                  icon: const Icon(Icons.save_rounded, size: 17),
                  label: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    emailController.dispose();

    if (result == null) return;

    try {
      final response = await ApiService.updateUser(
        token: widget.token,
        userId: int.parse(user['id'].toString()),
        name: result['name']!,
        email: result['email']!,
        role: result['role']!,
      );

      if (!mounted) return;

      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data pengguna berhasil diperbarui'),
            backgroundColor: successColor,
          ),
        );

        await loadUsers();
      } else {
        throw Exception(response['message'] ?? 'Gagal memperbarui pengguna');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui pengguna: $e'),
          backgroundColor: dangerColor,
        ),
      );
    }
  }

  // ==========================================
  // MENGHAPUS PENGGUNA
  // ==========================================

  Future<void> deleteUser(Map<String, dynamic> user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: dangerColor, size: 26),
              SizedBox(width: 10),
              Text(
                'Hapus Pengguna',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin menghapus '
            '${user['name']}?',
            style: const TextStyle(
              color: mutedColor,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal', style: TextStyle(color: mutedColor)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: dangerColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              icon: const Icon(Icons.delete_outline_rounded, size: 17),
              label: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      final response = await ApiService.deleteUser(
        token: widget.token,
        userId: int.parse(user['id'].toString()),
      );

      if (!mounted) return;

      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengguna berhasil dihapus'),
            backgroundColor: successColor,
          ),
        );

        await loadUsers();
      } else {
        throw Exception(response['message'] ?? 'Gagal menghapus pengguna');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus pengguna: $e'),
          backgroundColor: dangerColor,
        ),
      );
    }
  }

  // ==========================================
  // PENCARIAN DAN FILTER
  // ==========================================

  List<Map<String, dynamic>> get filteredUsers {
    return users.where((user) {
      final name = user['name']?.toString().toLowerCase() ?? '';

      final email = user['email']?.toString().toLowerCase() ?? '';

      final role = user['role']?.toString().toLowerCase() ?? '';

      final matchesSearch =
          name.contains(searchQuery.toLowerCase()) ||
          email.contains(searchQuery.toLowerCase());

      bool matchesFilter = true;

      if (selectedFilter == 'Admin') {
        matchesFilter = role == 'admin';
      } else if (selectedFilter == 'Voter') {
        matchesFilter = role == 'voter';
      }

      return matchesSearch && matchesFilter;
    }).toList();
  }

  // ==========================================
  // STATISTIK PENGGUNA
  // ==========================================

  int get totalAdmin {
    return users.where((user) {
      return user['role']?.toString().toLowerCase() == 'admin';
    }).length;
  }

  int get totalVoter {
    return users.where((user) {
      return user['role']?.toString().toLowerCase() == 'voter';
    }).length;
  }

  // ==========================================
  // FORMAT TANGGAL
  // ==========================================

  String formatDate(dynamic date) {
    if (date == null) return '-';

    try {
      final parsedDate = DateTime.parse(date.toString());

      return '${parsedDate.day.toString().padLeft(2, '0')}/'
          '${parsedDate.month.toString().padLeft(2, '0')}/'
          '${parsedDate.year}';
    } catch (_) {
      return date.toString();
    }
  }

  // ==========================================
  // WARNA DAN LABEL ROLE
  // ==========================================

  Color roleColor(String role) {
    if (role.toLowerCase() == 'admin') {
      return purpleColor;
    }

    return primaryColor;
  }

  String roleLabel(String role) {
    if (role.toLowerCase() == 'admin') {
      return 'Administrator';
    }

    return 'Pemilih';
  }

  // ==========================================
  // FOTO PROFIL PENGGUNA
  // ==========================================

  Widget userAvatar({
    required String? photoUrl,
    required String initials,
    required Color color,
  }) {
    Widget defaultAvatar() {
      return Container(
        width: 51,
        height: 51,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(15),
        ),
        alignment: Alignment.center,
        child: Text(
          initials,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    if (photoUrl == null ||
        photoUrl.trim().isEmpty ||
        !photoUrl.startsWith('http')) {
      return defaultAvatar();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Image.network(
        photoUrl,
        width: 51,
        height: 51,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return Container(
            width: 51,
            height: 51,
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(15),
            ),
            alignment: Alignment.center,
            child: const SizedBox(
              width: 19,
              height: 19,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: primaryColor,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('GAGAL MEMUAT FOTO PENGGUNA: $photoUrl');
          debugPrint('ERROR: $error');
          return defaultAvatar();
        },
      ),
    );
  }

  // ==========================================
  // JUDUL BAGIAN
  // ==========================================

  Widget sectionTitle(String title, {Widget? trailing}) {
    final List<Widget> children = [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    ];

    if (trailing != null) {
      children.add(trailing);
    }

    return Row(children: children);
  }

  // ==========================================
  // KARTU STATISTIK
  // ==========================================

  Widget statisticCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 23),
          ),
          const SizedBox(height: 14),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, color: mutedColor)),
        ],
      ),
    );
  }

  // ==========================================
  // KARTU PENGGUNA
  // ==========================================

  Widget userCard(Map<String, dynamic> user) {
    final name = user['name']?.toString() ?? 'Tanpa Nama';
    final email = user['email']?.toString() ?? '-';
    final role = user['role']?.toString() ?? 'voter';
    final photoUrl = user['photo_url']?.toString();

    final initials = name.trim().isEmpty
        ? '?'
        : name.trim().substring(0, 1).toUpperCase();

    final color = roleColor(role);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(radius: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          userAvatar(photoUrl: photoUrl, initials: initials, color: color),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: mutedColor),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 5,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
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
                        roleLabel(role),
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      'Terdaftar: ${formatDate(user['created_at'])}',
                      style: const TextStyle(fontSize: 10, color: mutedColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Pilihan pengguna',
            icon: const Icon(Icons.more_vert_rounded, color: mutedColor),
            onSelected: (value) {
              if (value == 'edit') {
                editUser(user);
              } else if (value == 'delete') {
                deleteUser(user);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 19, color: primaryColor),
                    SizedBox(width: 10),
                    Text('Edit Pengguna'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 19, color: dangerColor),
                    SizedBox(width: 10),
                    Text(
                      'Hapus Pengguna',
                      style: TextStyle(color: dangerColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAMPILAN LOADING
  // ==========================================

  Widget loadingView() {
    return const Center(child: CircularProgressIndicator(color: primaryColor));
  }

  // ==========================================
  // TAMPILAN ERROR
  // ==========================================

  Widget errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFCEEEE),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.cloud_off_outlined,
                size: 50,
                color: dangerColor,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Gagal Memuat Pengguna',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: const TextStyle(color: mutedColor, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: loadUsers,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAMPILAN DATA KOSONG
  // ==========================================

  Widget emptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: lightBlue,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: const Icon(
                Icons.people_outline_rounded,
                size: 55,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Pengguna Tidak Ditemukan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Belum ada pengguna yang sesuai dengan pencarian.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // FILTER CHIP
  // ==========================================

  Widget filterChip(String label) {
    final isSelected = selectedFilter == label;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          selectedFilter = label;
        });
      },
      selectedColor: primaryColor,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : textColor,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      side: BorderSide(color: isSelected ? primaryColor : borderColor),
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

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
              Icons.manage_accounts_rounded,
              size: 115,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.admin_panel_settings_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'ADMINISTRASI SISTEM',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18),
              Text(
                'Manajemen Pengguna',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Pantau dan kelola akun administrator serta pemilih dalam sistem E-Voting.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 18),
              Row(
                children: [
                  Icon(
                    Icons.verified_user_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Pengelolaan akun pengguna',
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

  // ==========================================
  // TAMPILAN UTAMA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Manajemen Pengguna',
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        backgroundColor: Colors.white,
        foregroundColor: textColor,
        elevation: 0,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadUsers,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: isLoading
          ? loadingView()
          : errorMessage != null
          ? errorView()
          : RefreshIndicator(
              onRefresh: loadUsers,
              color: primaryColor,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth > 850
                              ? 850
                              : double.infinity,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildHeader(),
                              const SizedBox(height: 23),
                              sectionTitle('Statistik Pengguna'),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  statisticCard(
                                    title: 'Total Pengguna',
                                    value: users.length,
                                    icon: Icons.people_outline,
                                    color: primaryColor,
                                  ),
                                  statisticCard(
                                    title: 'Administrator',
                                    value: totalAdmin,
                                    icon: Icons.admin_panel_settings_outlined,
                                    color: purpleColor,
                                  ),
                                  statisticCard(
                                    title: 'Pemilih',
                                    value: totalVoter,
                                    icon: Icons.how_to_vote_outlined,
                                    color: successColor,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 25),
                              sectionTitle(
                                'Daftar Pengguna',
                                trailing: Text(
                                  '${filteredUsers.length} pengguna',
                                  style: const TextStyle(
                                    color: mutedColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // PENCARIAN
                              TextField(
                                onChanged: (value) {
                                  setState(() {
                                    searchQuery = value;
                                  });
                                },
                                decoration: InputDecoration(
                                  hintText: 'Cari nama atau email pengguna...',
                                  hintStyle: const TextStyle(
                                    color: mutedColor,
                                    fontSize: 12,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    color: primaryColor,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 15,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: borderColor,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: borderColor,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: primaryColor,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 13),

                              // FILTER
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    filterChip('Semua'),
                                    const SizedBox(width: 8),
                                    filterChip('Admin'),
                                    const SizedBox(width: 8),
                                    filterChip('Voter'),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 17),

                              // DAFTAR PENGGUNA
                              if (filteredUsers.isEmpty)
                                SizedBox(height: 250, child: emptyView())
                              else
                                ...filteredUsers.map(userCard),

                              const SizedBox(height: 12),

                              // INFORMASI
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
                                    Icon(
                                      Icons.info_outline_rounded,
                                      color: primaryColor,
                                      size: 19,
                                    ),
                                    SizedBox(width: 9),
                                    Expanded(
                                      child: Text(
                                        'Admin dapat mengubah informasi akun dan mengatur peran pengguna. Pastikan perubahan dilakukan dengan benar.',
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
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
