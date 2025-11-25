import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/amiibo_list.dart';

class SharedPrefService {
  static const _favoritesKey = 'favoriteAmiibos';

  String _getIdentifier(Amiibo amiibo) => '${amiibo.head}-${amiibo.tail}';

  Future<void> saveFavorite(Amiibo amiibo) async {
    final prefs = await SharedPreferences.getInstance();
    List<Amiibo> favorites = await getFavorites();

    bool isExist = favorites.any(
        (fav) => _getIdentifier(fav) == _getIdentifier(amiibo));
    
    if (!isExist) {
      favorites.add(amiibo);
      final List<String> favoriteStrings = 
          favorites.map((a) => json.encode(a.toJson())).toList();
      await prefs.setStringList(_favoritesKey, favoriteStrings);
    }
  }

  Future<List<Amiibo>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? favoriteStrings = prefs.getStringList(_favoritesKey);

    if (favoriteStrings == null) {
      return [];
    }
    return favoriteStrings.map((str) {
      return Amiibo.fromJson(json.decode(str));
    }).toList();
  }

  Future<void> removeFavorite(Amiibo amiibo) async {
    final prefs = await SharedPreferences.getInstance();
    List<Amiibo> favorites = await getFavorites();
    
    favorites.removeWhere(
        (fav) => _getIdentifier(fav) == _getIdentifier(amiibo));
    
    final List<String> favoriteStrings = 
        favorites.map((a) => json.encode(a.toJson())).toList();
    await prefs.setStringList(_favoritesKey, favoriteStrings);
  }

  Future<bool> isFavorite(Amiibo amiibo) async {
    List<Amiibo> favorites = await getFavorites();
    return favorites.any(
        (fav) => _getIdentifier(fav) == _getIdentifier(amiibo));
  }
}