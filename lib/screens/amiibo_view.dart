import 'package:flutter/material.dart';
import '../models/amiibo_list.dart'; 
import '../services/amiibo_service.dart'; 
import '../services/sharedpref_service.dart'; 
import 'amiibo_detail.dart';

class AmiiboView extends StatefulWidget {
  const AmiiboView({super.key});

  @override
  State<AmiiboView> createState() => _AmiiboViewState();
}

class _AmiiboViewState extends State<AmiiboView> {
  final AmiiboService _apiService = AmiiboService();
  final SharedPrefService _storageService = SharedPrefService();
  late Future<List<Amiibo>> _amiiboListFuture;
  Set<String> _favoriteIdentifiers = {}; 

  @override
  void initState() {
    super.initState();
    _amiiboListFuture = _apiService.fetchAmiiboList();
    _loadFavoritesStatus();
  }

  String _getIdentifier(Amiibo amiibo) => '${amiibo.head}-${amiibo.tail}';

  void _loadFavoritesStatus() async {
    final favorites = await _storageService.getFavorites();
    setState(() {
      _favoriteIdentifiers = favorites.map((a) => _getIdentifier(a)).toSet();
    });
  }

  void _toggleFavorite(Amiibo amiibo) async {
    final identifier = _getIdentifier(amiibo);
    if (_favoriteIdentifiers.contains(identifier)) {
      await _storageService.removeFavorite(amiibo);
    } else {
      await _storageService.saveFavorite(amiibo);
    }
    _loadFavoritesStatus(); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nintendo Amiibo List'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Amiibo>>(
        future: _amiiboListFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator()); 
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: Gagal memuat data.'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada data Amiibo.'));
          }

          final amiiboList = snapshot.data!;
          return ListView.builder(
            itemCount: amiiboList.length,
            itemBuilder: (context, index) {
              final amiibo = amiiboList[index];
              final isFav = _favoriteIdentifiers.contains(_getIdentifier(amiibo));
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AmiiboDetail(amiibo: amiibo),
                      ),
                    );
                    _loadFavoritesStatus(); 
                  },
                  leading: amiibo.image.isNotEmpty
                      ? Image.network(amiibo.image, width: 50, height: 50, fit: BoxFit.cover)
                      : const Icon(Icons.broken_image),
                  title: Text(amiibo.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('GameSeries: ${amiibo.gameSeries}'),
                  trailing: IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.grey,
                    ),
                    onPressed: () => _toggleFavorite(amiibo),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}