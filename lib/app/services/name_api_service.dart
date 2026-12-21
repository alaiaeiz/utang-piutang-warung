
import 'dart:convert';

import 'package:http/http.dart' as http;

class NameApiService {
  static const String _baseUrl = 'https://dummyjson.com/users';

  Future<List<String>> fetchNames() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl?limit=100'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal mengambil data nama. Status: ${response.statusCode}',
        );
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      final List<dynamic> users = data['users'] as List<dynamic>;

      final names = users.map((user) {
        final firstName = user['firstName']?.toString() ?? '';
        final lastName = user['lastName']?.toString() ?? '';

        return '$firstName $lastName'.trim();
      }).where((name) => name.isNotEmpty).toSet().toList();

      names.sort();

      return names;
    } catch (e) {
      throw Exception('Terjadi kesalahan saat mengambil nama: $e');
    }
  }
}
