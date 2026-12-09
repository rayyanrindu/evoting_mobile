import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_theme.dart';
import '../services/api_service.dart';

class ProfilePage extends StatefulWidget {
  final String token;

  const ProfilePage({super.key, required this.token});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? profile;

  bool isLoading = true;
  bool isSaving = false;
  bool isUploadingPhoto = false;
  bool isDeletingPhoto = false;

  String? errorMessage;

  final ImagePicker _imagePicker = ImagePicker();

  static Color get backgroundColor => AppTheme.pageBackground;
  static const Color primaryColor = Color(0xFF245B91);
  static const Color textColor = Color(0xFF26364A);
  static const Color mutedColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFC5D0DE);
  static const Color lightBlue = Color(0xFFEAF1F8);
  static const Color successColor = Color(0xFF16866F);
  static const Color dangerColor = Color(0xFFD45D5D);

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // ==========================================
  // DEKORASI CARD
  // ==========================================

  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: borderColor),
      boxShadow: [
        BoxShadow(
          color: textColor.withValues(alpha: 0.045),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // ==========================================
  // MEMUAT PROFIL
  // ==========================================

  Future<void> loadProfile() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getProfile(token: widget.token);

      if (!mounted) return;

      setState(() {
        profile = Map<String, dynamic>.from(result['data'] ?? {});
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

  // ==========================================
  // NOTIFIKASI
  // ==========================================

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? dangerColor : successColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ==========================================
  // URL FOTO PROFIL
  // ==========================================

  String? getProfilePhotoUrl() {
    final rawUrl = profile?['photo_url']?.toString();

    if (rawUrl == null || rawUrl.isEmpty) {
      return null;
    }

    try {
      final apiUri = Uri.parse(ApiService.baseUrl);
      final photoUri = Uri.parse(rawUrl);

      if (photoUri.hasScheme) {
        return photoUri
            .replace(
              scheme: apiUri.scheme,
              host: apiUri.host,
              port: apiUri.port,
            )
            .toString();
      }

      return apiUri.resolve(rawUrl).toString();
    } catch (_) {
      return rawUrl;
    }
  }

  // ==========================================
  // MEMILIH DAN UPLOAD FOTO
  // ==========================================

  Future<void> pickAndUploadPhoto() async {
    try {
      final XFile? selectedImage = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (selectedImage == null) return;

      if (!mounted) return;

      setState(() {
        isUploadingPhoto = true;
      });

      // Menggunakan XFile agar mendukung Chrome dan Android.
      final result = await ApiService.uploadProfilePhoto(
        token: widget.token,
        imageFile: selectedImage,
      );

      if (!mounted) return;

      await loadProfile();

      if (!mounted) return;

      showMessage(result['message'] ?? 'Foto profil berhasil diperbarui');
    } catch (error) {
      showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          isUploadingPhoto = false;
        });
      }
    }
  }

  // ==========================================
  // MENGHAPUS FOTO PROFIL
  // ==========================================

  Future<void> deleteProfilePhoto() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Foto Profil'),
          content: const Text('Apakah kamu yakin ingin menghapus foto profil?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: dangerColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    setState(() {
      isDeletingPhoto = true;
    });

    try {
      final result = await ApiService.deleteProfilePhoto(token: widget.token);

      if (!mounted) return;

      await loadProfile();

      if (!mounted) return;

      showMessage(result['message'] ?? 'Foto profil berhasil dihapus');
    } catch (error) {
      showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          isDeletingPhoto = false;
        });
      }
    }
  }

  // ==========================================
  // UPDATE PROFIL
  // ==========================================

  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    if (name.isEmpty || email.isEmpty) {
      showMessage('Nama dan email wajib diisi', isError: true);
      return;
    }

    if (!email.contains('@')) {
      showMessage('Format email tidak valid', isError: true);
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final result = await ApiService.updateProfile(
        token: widget.token,
        name: name,
        email: email,
      );

      if (!mounted) return;

      showMessage(result['message'] ?? 'Profil berhasil diperbarui');

      await loadProfile();
    } catch (error) {
      if (!mounted) return;

      showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // ==========================================
  // DIALOG EDIT PROFIL
  // ==========================================

  void showEditProfileDialog() {
    final nameController = TextEditingController(
      text: profile?['name']?.toString() ?? '',
    );

    final emailController = TextEditingController(
      text: profile?['email']?.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        bool processing = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(21),
              ),
              title: const Text(
                'Edit Profil',
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: inputDecoration(
                          'Nama Lengkap',
                          Icons.person_outline,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: inputDecoration(
                          'Alamat Email',
                          Icons.email_outlined,
                        ),
                        validator: (value) {
                          if (value == null || !value.contains('@')) {
                            return 'Email tidak valid';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: processing
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: processing
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {
                            processing = true;
                          });

                          Navigator.pop(dialogContext);

                          await updateProfile(
                            name: nameController.text.trim(),
                            email: emailController.text.trim(),
                          );
                        },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      emailController.dispose();
    });
  }

  // ==========================================
  // DIALOG GANTI PASSWORD
  // ==========================================

  void showChangePasswordDialog() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    bool hideCurrent = true;
    bool hideNew = true;
    bool hideConfirm = true;
    bool processing = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(21),
              ),
              title: const Text(
                'Ganti Password',
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: currentController,
                        obscureText: hideCurrent,
                        decoration: inputDecoration(
                          'Password Lama',
                          Icons.lock_outline,
                          suffix: IconButton(
                            onPressed: () {
                              setDialogState(() {
                                hideCurrent = !hideCurrent;
                              });
                            },
                            icon: Icon(
                              hideCurrent
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: newController,
                        obscureText: hideNew,
                        decoration: inputDecoration(
                          'Password Baru',
                          Icons.lock_reset,
                          suffix: IconButton(
                            onPressed: () {
                              setDialogState(() {
                                hideNew = !hideNew;
                              });
                            },
                            icon: Icon(
                              hideNew ? Icons.visibility_off : Icons.visibility,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: confirmController,
                        obscureText: hideConfirm,
                        decoration: inputDecoration(
                          'Konfirmasi Password Baru',
                          Icons.verified_user_outlined,
                          suffix: IconButton(
                            onPressed: () {
                              setDialogState(() {
                                hideConfirm = !hideConfirm;
                              });
                            },
                            icon: Icon(
                              hideConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: processing
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: processing
                      ? null
                      : () async {
                          final current = currentController.text;
                          final password = newController.text;
                          final confirm = confirmController.text;

                          if (current.isEmpty ||
                              password.isEmpty ||
                              confirm.isEmpty) {
                            showMessage(
                              'Semua kolom wajib diisi',
                              isError: true,
                            );
                            return;
                          }

                          if (password.length < 8) {
                            showMessage(
                              'Password minimal 8 karakter',
                              isError: true,
                            );
                            return;
                          }

                          if (password != confirm) {
                            showMessage(
                              'Konfirmasi password tidak sama',
                              isError: true,
                            );
                            return;
                          }

                          setDialogState(() {
                            processing = true;
                          });

                          try {
                            final result = await ApiService.changePassword(
                              token: widget.token,
                              currentPassword: current,
                              newPassword: password,
                            );

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext);

                            showMessage(
                              result['message'] ?? 'Password berhasil diubah',
                            );
                          } catch (error) {
                            if (!dialogContext.mounted) return;

                            setDialogState(() {
                              processing = false;
                            });

                            showMessage(error.toString(), isError: true);
                          }
                        },
                  child: processing
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      currentController.dispose();
      newController.dispose();
      confirmController.dispose();
    });
  }

  // ==========================================
  // INPUT DECORATION
  // ==========================================

  InputDecoration inputDecoration(
    String label,
    IconData icon, {
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryColor),
      suffixIcon: suffix,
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
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
    );
  }

  // ==========================================
  // FOTO PROFIL
  // ==========================================

  Widget buildAvatar() {
    final photoUrl = getProfilePhotoUrl();

    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.8),
              width: 2,
            ),
          ),
          child: CircleAvatar(
            radius: 48,
            backgroundColor: Colors.white,
            backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
            onBackgroundImageError: photoUrl == null ? null : (_, __) {},
            child: photoUrl == null
                ? const Icon(
                    Icons.person_rounded,
                    size: 53,
                    color: primaryColor,
                  )
                : null,
          ),
        ),
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: isUploadingPhoto ? null : pickAndUploadPhoto,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: isUploadingPhoto
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryColor,
                      ),
                    )
                  : const Icon(
                      Icons.camera_alt_rounded,
                      color: primaryColor,
                      size: 20,
                    ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // HEADER PROFIL
  // ==========================================

  Widget buildProfileHeader() {
    final name = profile?['name']?.toString() ?? '-';
    final email = profile?['email']?.toString() ?? '-';
    final role = profile?['role']?.toString() ?? '-';

    final isAdmin = role.toLowerCase() == 'admin';
    final hasPhoto = (profile?['photo_url']?.toString() ?? '').isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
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
              Icons.account_circle_rounded,
              size: 130,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Column(
            children: [
              buildAvatar(),
              const SizedBox(height: 10),
              const Text(
                'Ketuk ikon kamera untuk mengganti foto',
                style: TextStyle(color: Colors.white70, fontSize: 10),
              ),
              if (hasPhoto) ...[
                const SizedBox(height: 7),
                TextButton.icon(
                  onPressed: isDeletingPhoto ? null : deleteProfilePhoto,
                  icon: isDeletingPhoto
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.delete_outline, size: 16),
                  label: const Text(
                    'Hapus Foto',
                    style: TextStyle(fontSize: 11),
                  ),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 13),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isAdmin
                          ? Icons.admin_panel_settings_rounded
                          : Icons.verified_user_rounded,
                      size: 16,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      role.toUpperCase(),
                      style: const TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified_rounded, color: Colors.white, size: 17),
                  SizedBox(width: 7),
                  Text(
                    'Akun E-Voting Terdaftar',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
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
  // JUDUL BAGIAN
  // ==========================================

  Widget buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 21),
          const SizedBox(width: 9),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // KARTU INFORMASI
  // ==========================================

  Widget buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: mutedColor),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // KARTU PENGATURAN
  // ==========================================

  Widget buildActionCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
    bool loading = false,
  }) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: cardDecoration(),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: loading
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryColor,
                      ),
                    )
                  : Icon(icon, color: color, size: 23),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 11, color: mutedColor),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: mutedColor,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // KONTEN PROFIL
  // ==========================================

  Widget buildProfileContent() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
      children: [
        buildSectionTitle('Informasi Akun', Icons.badge_outlined),
        buildInfoCard(
          icon: Icons.person_outline_rounded,
          title: 'Nama Lengkap',
          value: profile?['name']?.toString() ?? '-',
          color: primaryColor,
        ),
        buildInfoCard(
          icon: Icons.email_outlined,
          title: 'Alamat Email',
          value: profile?['email']?.toString() ?? '-',
          color: const Color(0xFF8064B5),
        ),
        buildInfoCard(
          icon: Icons.admin_panel_settings_outlined,
          title: 'Hak Akses',
          value: profile?['role']?.toString().toUpperCase() ?? '-',
          color: successColor,
        ),
        buildInfoCard(
          icon: Icons.calendar_month_outlined,
          title: 'Tanggal Bergabung',
          value: profile?['created_at']?.toString() ?? '-',
          color: const Color(0xFFE58B32),
        ),
        const SizedBox(height: 17),
        buildSectionTitle('Pengaturan Akun', Icons.settings_outlined),
        buildActionCard(
          icon: Icons.edit_rounded,
          title: 'Edit Profil',
          description: 'Ubah nama lengkap dan alamat email',
          color: primaryColor,
          loading: isSaving,
          onTap: showEditProfileDialog,
        ),
        const SizedBox(height: 11),
        buildActionCard(
          icon: Icons.lock_reset_rounded,
          title: 'Ganti Password',
          description: 'Perbarui password untuk keamanan akun',
          color: const Color(0xFFE58B32),
          onTap: showChangePasswordDialog,
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: lightBlue,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_rounded, color: primaryColor, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Jaga keamanan akun dengan menggunakan password yang kuat dan tidak membagikannya kepada orang lain.',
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

  // ==========================================
  // TAMPILAN ERROR
  // ==========================================

  Widget buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 100),
        const Center(
          child: Icon(
            Icons.error_outline_rounded,
            color: dangerColor,
            size: 65,
          ),
        ),
        const SizedBox(height: 15),
        const Center(
          child: Text(
            'Gagal Memuat Profil',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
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
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: loadProfile,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ),
      ],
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
          'Profil Pengguna',
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        backgroundColor: Colors.white,
        foregroundColor: textColor,
        elevation: 0,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadProfile,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : errorMessage != null
          ? buildErrorState()
          : RefreshIndicator(
              onRefresh: loadProfile,
              color: primaryColor,
              child: Column(
                children: [
                  buildProfileHeader(),
                  Expanded(child: buildProfileContent()),
                ],
              ),
            ),
    );
  }
}
