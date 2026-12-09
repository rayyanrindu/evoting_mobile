import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ApiService {
  // ==========================================
  // BASE URL OTOMATIS
  // ==========================================

  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api';
    }

    return 'http://127.0.0.1:5000/api';
  }

  static const Duration requestTimeout = Duration(seconds: 30);

  // ==========================================
  // HELPER RESPONSE
  // ==========================================

  static Map<String, dynamic> _decodeResponse(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {
        'status': 'error',
        'message': 'Format respons server tidak valid',
      };
    } catch (_) {
      return {
        'status': 'error',
        'message':
            'Server mengirim respons tidak valid. HTTP ${response.statusCode}',
      };
    }
  }

  static Map<String, String> _headers({String? token, bool json = false}) {
    final headers = <String, String>{};

    if (json) {
      headers['Content-Type'] = 'application/json';
    }

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // ==========================================
  // HELPER MULTIPART UPLOAD
  // ==========================================

  static Future<Map<String, dynamic>> _uploadImage({
    required String url,
    required String token,
    required XFile imageFile,
    required String errorMessage,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('File foto kosong');
      }

      final request = http.MultipartRequest('POST', Uri.parse(url));

      request.headers['Authorization'] = 'Bearer $token';

      request.files.add(
        http.MultipartFile.fromBytes('photo', bytes, filename: imageFile.name),
      );

      final streamedResponse = await request.send().timeout(requestTimeout);

      final response = await http.Response.fromStream(streamedResponse)
          .timeout(requestTimeout);

      final result = _decodeResponse(response);

      if (response.statusCode == 200 && result['status'] == 'success') {
        return result;
      }

      throw Exception(result['message'] ?? errorMessage);
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception('$errorMessage: $e');
    }
  }

  // ==========================================
  // LOGIN
  // ==========================================

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/login'),
          headers: _headers(json: true),
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(requestTimeout);

    return _decodeResponse(response);
  }

  // ==========================================
  // REGISTER
  // ==========================================

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/register'),
          headers: _headers(json: true),
          body: jsonEncode({
            'name': name,
            'email': email,
            'password': password,
          }),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 201 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Registrasi gagal');
  }

  // ==========================================
  // ELECTION
  // ==========================================

  static Future<Map<String, dynamic>> getElections(String token) async {
    final response = await http
        .get(Uri.parse('$baseUrl/elections'), headers: _headers(token: token))
        .timeout(requestTimeout);

    return _decodeResponse(response);
  }

  static Future<Map<String, dynamic>> createElection({
    required String token,
    required String title,
    required String description,
    required String startDate,
    required String endDate,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/elections'),
          headers: _headers(token: token, json: true),
          body: jsonEncode({
            'title': title,
            'description': description,
            'start_date': startDate,
            'end_date': endDate,
          }),
        )
        .timeout(requestTimeout);

    return _decodeResponse(response);
  }

  static Future<Map<String, dynamic>> updateElectionStatus(
    String token,
    int electionId,
    String status,
  ) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/elections/$electionId/status'),
          headers: _headers(token: token, json: true),
          body: jsonEncode({'status': status}),
        )
        .timeout(requestTimeout);

    return _decodeResponse(response);
  }

  static Future<Map<String, dynamic>> deleteElection(
    String token,
    int electionId,
  ) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/elections/$electionId'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    return _decodeResponse(response);
  }

  // ==========================================
  // KANDIDAT
  // ==========================================

  static Future<List<dynamic>> getCandidates({
    required String token,
    required int electionId,
  }) async {
    final url = '$baseUrl/candidates/$electionId';

    debugPrint('========== GET CANDIDATES ==========');
    debugPrint('URL: $url');

    final response = await http
        .get(Uri.parse(url), headers: _headers(token: token))
        .timeout(requestTimeout);

    debugPrint('HTTP STATUS: ${response.statusCode}');

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      final data = result['data'];

      if (data is! List) {
        throw Exception('Format data kandidat tidak valid');
      }

      for (final item in data) {
        if (item is Map) {
          debugPrint('------------------------------');
          debugPrint('NAMA: ${item['name']}');
          debugPrint('PHOTO: ${item['photo']}');
          debugPrint('PHOTO URL: ${item['photo_url']}');
        }
      }

      debugPrint('====================================');

      return data;
    }

    throw Exception(result['message'] ?? 'Gagal mengambil data kandidat');
  }

  static Future<Map<String, dynamic>> createCandidate({
    required String token,
    required int electionId,
    required String name,
    required String vision,
    required String mission,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/candidates'),
          headers: _headers(token: token, json: true),
          body: jsonEncode({
            'election_id': electionId,
            'name': name,
            'vision': vision,
            'mission': mission,
          }),
        )
        .timeout(requestTimeout);

    return _decodeResponse(response);
  }

  static Future<Map<String, dynamic>> updateCandidate({
    required String token,
    required int candidateId,
    required String name,
    required String vision,
    required String mission,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/candidates/$candidateId'),
          headers: _headers(token: token, json: true),
          body: jsonEncode({
            'name': name,
            'vision': vision,
            'mission': mission,
          }),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal mengedit kandidat');
  }

  static Future<Map<String, dynamic>> deleteCandidate({
    required String token,
    required int candidateId,
  }) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/candidates/$candidateId'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal menghapus kandidat');
  }

  // ==========================================
  // UPLOAD FOTO KANDIDAT
  // ==========================================

  static Future<Map<String, dynamic>> uploadCandidatePhoto({
    required String token,
    required int candidateId,
    required XFile imageFile,
  }) async {
    final result = await _uploadImage(
      url: '$baseUrl/candidates/$candidateId/photo',
      token: token,
      imageFile: imageFile,
      errorMessage: 'Gagal mengunggah foto kandidat',
    );

    debugPrint('========== UPLOAD FOTO KANDIDAT ==========');
    debugPrint('HASIL UPLOAD: $result');
    debugPrint('==========================================');

    return result;
  }

  // ==========================================
  // HAPUS FOTO KANDIDAT
  // ==========================================

  static Future<Map<String, dynamic>> deleteCandidatePhoto({
    required String token,
    required int candidateId,
  }) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/candidates/$candidateId/photo'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal menghapus foto kandidat');
  }

  // ==========================================
  // VOTING
  // ==========================================

  static Future<Map<String, dynamic>> castVote({
    required String token,
    required int electionId,
    required int candidateId,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/vote'),
          headers: _headers(token: token, json: true),
          body: jsonEncode({
            'election_id': electionId,
            'candidate_id': candidateId,
          }),
        )
        .timeout(requestTimeout);

    return _decodeResponse(response);
  }

  static Future<Map<String, dynamic>> getVotingResults({
    required String token,
    required int electionId,
  }) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/elections/$electionId/results'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    return _decodeResponse(response);
  }

  static Future<Map<String, dynamic>> getVotingHistory({
    required String token,
  }) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/voting-history'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal mengambil riwayat voting');
  }

  // ==========================================
  // LOG AKTIVITAS
  // ==========================================

  static Future<Map<String, dynamic>> getActivityLogs({
    required String token,
  }) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/activity-logs'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal mengambil log aktivitas');
  }

  // ==========================================
  // MANAJEMEN PENGGUNA
  // ==========================================

  static Future<Map<String, dynamic>> getUsers({required String token}) async {
    final response = await http
        .get(Uri.parse('$baseUrl/users'), headers: _headers(token: token))
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal mengambil daftar pengguna');
  }

  static Future<Map<String, dynamic>> updateUser({
    required String token,
    required int userId,
    required String name,
    required String email,
    required String role,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/users/$userId'),
          headers: _headers(token: token, json: true),
          body: jsonEncode({'name': name, 'email': email, 'role': role}),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal memperbarui pengguna');
  }

  static Future<Map<String, dynamic>> deleteUser({
    required String token,
    required int userId,
  }) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/users/$userId'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal menghapus pengguna');
  }

  static Future<Map<String, dynamic>> getDashboardStatistics({
    required String token,
  }) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/dashboard-statistics'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal mengambil statistik dashboard');
  }

  // ==========================================
  // PROFIL PENGGUNA
  // ==========================================

  static Future<Map<String, dynamic>> getProfile({
    required String token,
  }) async {
    final response = await http
        .get(Uri.parse('$baseUrl/profile'), headers: _headers(token: token))
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal mengambil profil');
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String token,
    required String name,
    required String email,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/profile'),
          headers: _headers(token: token, json: true),
          body: jsonEncode({'name': name, 'email': email}),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal memperbarui profil');
  }

  static Future<Map<String, dynamic>> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/profile/password'),
          headers: _headers(token: token, json: true),
          body: jsonEncode({
            'current_password': currentPassword,
            'new_password': newPassword,
          }),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal mengubah password');
  }

  // ==========================================
  // UPLOAD FOTO PROFIL
  // ==========================================

  static Future<Map<String, dynamic>> uploadProfilePhoto({
    required String token,
    required XFile imageFile,
  }) async {
    return _uploadImage(
      url: '$baseUrl/profile/photo',
      token: token,
      imageFile: imageFile,
      errorMessage: 'Gagal mengunggah foto profil',
    );
  }

  // ==========================================
  // HAPUS FOTO PROFIL
  // ==========================================

  static Future<Map<String, dynamic>> deleteProfilePhoto({
    required String token,
  }) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/profile/photo'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal menghapus foto profil');
  }

  // ==========================================
  // PENGUMUMAN
  // ==========================================

  static Future<List<dynamic>> getAnnouncements({required String token}) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/announcements'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result['data'] ?? [];
    }

    throw Exception(result['message'] ?? 'Gagal mengambil pengumuman');
  }

  static Future<Map<String, dynamic>> createAnnouncement({
    required String token,
    required String title,
    required String content,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/announcements'),
          headers: _headers(token: token, json: true),
          body: jsonEncode({'title': title, 'content': content}),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 201 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal membuat pengumuman');
  }

  static Future<Map<String, dynamic>> updateAnnouncement({
    required String token,
    required int announcementId,
    required String title,
    required String content,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/announcements/$announcementId'),
          headers: _headers(token: token, json: true),
          body: jsonEncode({'title': title, 'content': content}),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal mengedit pengumuman');
  }

  static Future<Map<String, dynamic>> deleteAnnouncement({
    required String token,
    required int announcementId,
  }) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/announcements/$announcementId'),
          headers: _headers(token: token),
        )
        .timeout(requestTimeout);

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == 'success') {
      return result;
    }

    throw Exception(result['message'] ?? 'Gagal menghapus pengumuman');
  }
}
