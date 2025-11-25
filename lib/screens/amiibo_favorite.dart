import 'package:flutter/material.dart';
import '../models/amiibo_list.dart'; 
import '../services/sharedpref_service.dart'; 
import 'amiibo_detail.dart'; 

class AmiiboFavorite extends StatefulWidget {
  const AmiiboFavorite({super.key});

  @override
  State<AmiiboFavorite> createState() => _AmiiboFavoriteState();
}

class _AmiiboFavoriteState extends State<AmiiboFavorite> {
  final SharedPrefService _storageService = SharedPrefService();
  late Future<List<Amiibo>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    setState(() {
      _favoritesFuture = _storageService.getFavorites();
    });
  }

  String _getIdentifier(Amiibo amiibo) => '${amiibo.head}${amiibo.tail}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Amiibo>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: Gagal memuat data favorite.'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada Amiibo di daftar Favorite.'));
          }

          final favoriteList = snapshot.data!;
          return ListView.builder(
            itemCount: favoriteList.length,
            itemBuilder: (context, index) {
              final amiibo = favoriteList[index];
      
              return Dismissible(
                key: Key(_getIdentifier(amiibo)), 
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20.0),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                direction: DismissDirection.endToStart, 
                onDismissed: (direction) async {
                  await _storageService.removeFavorite(amiibo);
                  _loadFavorites(); 
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${amiibo.name} dihapus dari Favorites'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AmiiboDetail(amiibo: amiibo),
                        ),
                      ).then((_) => _loadFavorites()); 
                    },
                    leading: amiibo.image.isNotEmpty
                        ? Image.network(amiibo.image, width: 50, height: 50, fit: BoxFit.cover)
                        : const Icon(Icons.broken_image),
                    title: Text(amiibo.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(amiibo.gameSeries),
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