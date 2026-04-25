import 'package:flutter/material.dart';
import 'package:halaph/models/destination.dart';
import 'package:halaph/services/destination_service.dart';
import 'package:halaph/services/favorites_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _favoritesService = FavoritesService();
  List<Destination> _favorites = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final ids = await _favoritesService.getFavorites();
      final dests = await Future.wait(ids.map((id) => DestinationService.getDestination(id)));
      setState(() {
        _favorites = dests.where((e) => e != null).map((e) => e!).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
              ? const Center(child: Text('No favorites yet'))
              : ListView.builder(
                  itemCount: _favorites.length,
                  itemBuilder: (context, index) {
                    final d = _favorites[index];
                    return ListTile(
                      leading: d.imageUrl.isNotEmpty
                          ? Image.network(d.imageUrl, width: 48, height: 48, fit: BoxFit.cover)
                          : const SizedBox(width: 48, height: 48),
                      title: Text(d.name),
                      subtitle: Text(d.location),
                    );
                  },
                ),
    );
  }
}
