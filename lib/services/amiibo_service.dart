import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/amiibo_list.dart';

class AmiiboService {
  static const String _baseUrl = 'https://www.amiiboapi.com/api/amiibo'; 

  Future<List<Amiibo>> fetchAmiiboList() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> amiiboData = data['amiibo'];
        return amiiboData.map((json) => Amiibo.fromJson(json)).toList(); 
      } else {
        throw Exception('Gagal memuat data Amiibo. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan koneksi/parsing: $e');
    }
  }
}