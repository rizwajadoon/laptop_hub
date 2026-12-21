import 'package:flutter/material.dart';

import 'laptop_detail_screen.dart';
import 'models/laptop.dart';
import 'models/laptop_repository.dart';
import 'services/user_preferences.dart';
import 'widgets/laptop_image.dart';
import 'widgets/favourite_heart_button.dart';
import 'widgets/order_card.dart';

/// Laptops the user hearted on Home; persisted via SharedPreferences.
class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  static const Color navy = Color(0xFF173B63);
  Set<String> _favouriteKeys = {};
  bool _loaded = false;
  // Cached so rebuilds do not resubscribe and flash the loading spinner.
  late final Stream<List<Laptop>> _laptopsStream =
      LaptopRepository.getLaptopsStream();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final keys = await UserPreferences.getFavouriteLaptops();
    if (mounted) {
      setState(() {
        _favouriteKeys = keys;
        _loaded = true;
      });
    }
  }

  static String keyFor(Laptop laptop) =>
      (laptop.id != null && laptop.id!.isNotEmpty) ? laptop.id! : laptop.name;

  Future<void> _remove(Laptop laptop) async {
    setState(() {
      _favouriteKeys.remove(keyFor(laptop));
      _favouriteKeys.remove(laptop.name);
    });
    await UserPreferences.saveFavouriteLaptops(_favouriteKeys);
    if (mounted) Favourites.showFeedback(context, false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: laptopHubAppBar('Favourites'),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator(color: navy))
          : StreamBuilder<List<Laptop>>(
              stream: _laptopsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: navy),
                  );
                }
                if (snapshot.hasError) {
                  return _empty(
                    Icons.error_outline_rounded,
                    'Could not load favourites',
                    '${snapshot.error}',
                  );
                }
                final favourites = (snapshot.data ?? [])
                    .where(
                      (l) =>
                          _favouriteKeys.contains(keyFor(l)) ||
                          _favouriteKeys.contains(l.name),
                    )
                    .toList();
                if (favourites.isEmpty) {
                  return _empty(
                    Icons.favorite_border_rounded,
                    'No favourites yet',
                    'Tap the heart on any laptop and it will appear here.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: favourites.length,
                  itemBuilder: (context, index) {
                    final laptop = favourites[index];
                    return Card(
                      color: Colors.white,
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(5),
                          child: LaptopImageWidget(
                            imagePath: laptop.image,
                            imageBytes: laptop.imageBytes,
                            fit: BoxFit.contain,
                            iconSize: 32,
                            label: laptop.brand,
                          ),
                        ),
                        title: Text(
                          laptop.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        subtitle: Text(
                          '${laptop.price}\n${laptop.specs}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.favorite_rounded,
                            color: Colors.redAccent,
                          ),
                          tooltip: 'Remove from favourites',
                          onPressed: () => _remove(laptop),
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  LaptopDetailsScreen(laptop: laptop),
                            ),
                          );
                          await _load();
                        },
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _empty(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
