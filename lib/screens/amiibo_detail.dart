import 'package:flutter/material.dart';
import '../models/amiibo_list.dart'; 
import '../services/sharedpref_service.dart'; 

class AmiiboDetail extends StatefulWidget {
  final Amiibo amiibo;
  const AmiiboDetail({super.key, required this.amiibo});

  @override
  State<AmiiboDetail> createState() => _AmiiboDetailState();
}

class _AmiiboDetailState extends State<AmiiboDetail> {
  final SharedPrefService _storageService = SharedPrefService();
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  void _checkFavoriteStatus() async {
    bool isFav = await _storageService.isFavorite(widget.amiibo);
    setState(() {
      _isFavorite = isFav;
    });
  }

  void _toggleFavorite() async {
    if (_isFavorite) {
      await _storageService.removeFavorite(widget.amiibo);
    } else {
      await _storageService.saveFavorite(widget.amiibo);
    }
    _checkFavoriteStatus();
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final amiibo = widget.amiibo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Amiibo Details'), 
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: _toggleFavorite, 
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: amiibo.image.isNotEmpty
                  ? Image.network(amiibo.image, height: 200, fit: BoxFit.contain)
                  : const Icon(Icons.broken_image, size: 200),
            ),
            const SizedBox(height: 16),
            Text(
              amiibo.name,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            _buildDetailRow('Amiibo Series', amiibo.amiiboSeries),
            _buildDetailRow('Character', amiibo.character),
            _buildDetailRow('Game Series', amiibo.gameSeries),
            _buildDetailRow('Type', amiibo.type),
            _buildDetailRow('Head', amiibo.head),
            _buildDetailRow('Tail', amiibo.tail),

            const Divider(height: 30),
            
            const Text(
              'Release Dates',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (amiibo.release.au != null) _buildDetailRow('Australia', amiibo.release.au!),
            if (amiibo.release.eu != null) _buildDetailRow('Europe', amiibo.release.eu!),
            if (amiibo.release.jp != null) _buildDetailRow('Japan', amiibo.release.jp!),
            if (amiibo.release.na != null) _buildDetailRow('North America', amiibo.release.na!),
          ],
        ),
      ),
    );
  }
}