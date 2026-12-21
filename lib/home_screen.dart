import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/laptop.dart';
import 'models/laptop_repository.dart';
import 'services/laptop_filter.dart';
import 'services/user_preferences.dart';
import 'widgets/laptop_image.dart';
import 'widgets/favourite_heart_button.dart';
import 'cart_screen.dart';
import 'widgets/notification_bell.dart';
import 'laptop_detail_screen.dart';
import 'add_product_screen.dart';
import 'profile_screen.dart';
import 'category_laptops_screen.dart';
import 'favourites_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color navyDark = Color(0xFF0D1B2A);
  static const Color navy = Color(0xFF173B63);
  static const Color accentOrange = Color(0xFFFF6B00);
  static const Color cyanNeon = Color(0xFF00E5FF);

  int _selectedCategoryIndex = 0;
  int _bottomNavIndex = 0;
  bool _isGridView = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  // Cache the stream: creating a new stream on every build made
  // StreamBuilder resubscribe and flash the loading state, which disposed
  // the search TextField and stole focus after the first letter.
  late final Stream<List<Laptop>> _laptopsStream =
      LaptopRepository.getLaptopsStream();
  String _sortOption = 'Recommended';
  int? _minPrice;
  int? _maxPrice;
  String _conditionFilter = 'All';
  String _cityFilter = 'All';
  List<String> _recentlyViewedKeys = const [];

  final Set<String> _favoriteKeys = {};

  final List<Map<String, dynamic>> _categories = const [
    {'icon': Icons.stars_rounded, 'title': 'All'},
    {'icon': Icons.local_fire_department_rounded, 'title': 'Flash Sale'},
    {'icon': Icons.sports_esports_rounded, 'title': 'Gaming Laptops'},
    {'icon': Icons.laptop_mac_rounded, 'title': 'MacBooks'},
    {'icon': Icons.work_rounded, 'title': 'Business'},
    {'icon': Icons.verified_rounded, 'title': 'Refurbished'},
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedCategoryPreference();
    _loadFavourites();
    _loadRecentlyViewed();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadFavourites() async {
    final favourites = await UserPreferences.getFavouriteLaptops();
    if (mounted) {
      setState(() {
        _favoriteKeys
          ..clear()
          ..addAll(favourites);
      });
    }
  }

  Future<void> _loadRecentlyViewed() async {
    final recent = await UserPreferences.getRecentlyViewed();
    if (mounted) {
      setState(() {
        _recentlyViewedKeys = recent;
      });
    }
  }

  static String _favouriteKey(Laptop laptop) =>
      (laptop.id != null && laptop.id!.isNotEmpty) ? laptop.id! : laptop.name;

  bool _isFavourite(Laptop laptop) =>
      _favoriteKeys.contains(_favouriteKey(laptop)) ||
      _favoriteKeys.contains(laptop.name);

  Future<void> _loadSavedCategoryPreference() async {
    final savedCategory = await UserPreferences.getLastCategory();
    final index = _categories.indexWhere(
      (cat) => cat['title'] == savedCategory,
    );
    if (index != -1 && mounted) {
      setState(() {
        _selectedCategoryIndex = index;
      });
    }
  }

  List<Laptop> _filterLaptops(List<Laptop> allLaptops) {
    return LaptopFilter.apply(
      allLaptops,
      searchQuery: _searchQuery,
      category: _categories[_selectedCategoryIndex]['title'] as String,
      sortOption: _sortOption,
      minPrice: _minPrice,
      maxPrice: _maxPrice,
      condition: _conditionFilter,
      city: _cityFilter,
    );
  }

  bool get _hasActiveFilters =>
      _sortOption != 'Recommended' ||
      _minPrice != null ||
      _maxPrice != null ||
      _conditionFilter != 'All' ||
      _cityFilter != 'All';

  void _clearFilters() {
    setState(() {
      _sortOption = 'Recommended';
      _minPrice = null;
      _maxPrice = null;
      _conditionFilter = 'All';
      _cityFilter = 'All';
    });
  }

  Future<void> _openDetail(Laptop laptop) async {
    await UserPreferences.addRecentlyViewed(_favouriteKey(laptop));
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LaptopDetailsScreen(laptop: laptop),
      ),
    );
    await _loadRecentlyViewed();
    await _loadFavourites();
  }

  Widget _buildRecentlyViewed(List<Laptop> allLaptops) {
    final byKey = <String, Laptop>{
      for (final laptop in allLaptops) _favouriteKey(laptop): laptop,
      for (final laptop in allLaptops) laptop.name: laptop,
    };
    final recent = <Laptop>[];
    final seen = <String>{};
    for (final key in _recentlyViewedKeys) {
      final laptop = byKey[key];
      if (laptop != null && seen.add(_favouriteKey(laptop))) {
        recent.add(laptop);
      }
    }
    if (recent.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.history_rounded, size: 18, color: navy),
            SizedBox(width: 6),
            Text(
              'Recently Viewed',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: navy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 132,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: recent.length,
            itemBuilder: (context, index) {
              final laptop = recent[index];
              return GestureDetector(
                onTap: () => _openDetail(laptop),
                child: Container(
                  width: 128,
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE9EEF5)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0C000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          Center(
                            child: LaptopImageWidget(
                              imagePath: laptop.image,
                              imageBytes: laptop.imageBytes,
                              fit: BoxFit.contain,
                              height: 58,
                              width: double.infinity,
                              label: laptop.brand,
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: FavouriteHeartButton(
                              isFavourite: _isFavourite(laptop),
                              onToggle: () => _toggleFavorite(laptop),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        laptop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF172B4D),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        laptop.price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  void _showSortSheet(List<Laptop> allLaptops) {
    const sortOptions = [
      'Recommended',
      'Price: Low to High',
      'Price: High to Low',
      'Name A-Z',
    ];
    final conditions =
        <String>{
          'All',
          for (final laptop in allLaptops)
            if (laptop.condition.trim().isNotEmpty) laptop.condition.trim(),
        }.toList()..sort(
          (a, b) => a == 'All'
              ? -1
              : b == 'All'
              ? 1
              : a.toLowerCase().compareTo(b.toLowerCase()),
        );

    // City filter only appears when listings actually carry a city
    // (sellers add it when posting); seed listings have no city.
    final cities =
        <String>{
          'All',
          for (final laptop in allLaptops)
            if ((laptop.location ?? '').trim().isNotEmpty)
              laptop.location!.trim(),
        }.toList()..sort(
          (a, b) => a == 'All'
              ? -1
              : b == 'All'
              ? 1
              : a.toLowerCase().compareTo(b.toLowerCase()),
        );

    String tempSort = _sortOption;
    String tempCondition = _conditionFilter;
    String tempCity = _cityFilter;
    final minController = TextEditingController(
      text: _minPrice?.toString() ?? '',
    );
    final maxController = TextEditingController(
      text: _maxPrice?.toString() ?? '',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            Widget sectionTitle(String title) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: navy,
                  ),
                ),
              ),
            );

            Widget priceField(TextEditingController controller, String label) {
              return Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: label,
                    prefixText: 'Rs. ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              );
            }

            void setRange(int? min, int? max) {
              setSheetState(() {
                minController.text = min?.toString() ?? '';
                maxController.text = max?.toString() ?? '';
              });
            }

            return SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 12, 0),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Sort & Filters',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: navy,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setSheetState(() {
                                tempSort = 'Recommended';
                                tempCondition = 'All';
                                tempCity = 'All';
                                minController.clear();
                                maxController.clear();
                              });
                            },
                            child: const Text('Clear all'),
                          ),
                        ],
                      ),
                    ),
                    sectionTitle('Sort by'),
                    for (final option in sortOptions)
                      ListTile(
                        dense: true,
                        leading: Icon(
                          tempSort == option
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: navy,
                        ),
                        title: Text(
                          option,
                          style: TextStyle(
                            fontWeight: tempSort == option
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: navy,
                          ),
                        ),
                        onTap: () => setSheetState(() => tempSort = option),
                      ),
                    sectionTitle('Price range'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          priceField(minController, 'Min price'),
                          const SizedBox(width: 12),
                          priceField(maxController, 'Max price'),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            label: const Text('Under Rs. 50,000'),
                            onPressed: () => setRange(null, 50000),
                          ),
                          ActionChip(
                            label: const Text('Rs. 50,000 - 100,000'),
                            onPressed: () => setRange(50000, 100000),
                          ),
                          ActionChip(
                            label: const Text('Rs. 100,000 - 200,000'),
                            onPressed: () => setRange(100000, 200000),
                          ),
                          ActionChip(
                            label: const Text('Above Rs. 200,000'),
                            onPressed: () => setRange(200000, null),
                          ),
                        ],
                      ),
                    ),
                    sectionTitle('Condition'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final condition in conditions)
                            ChoiceChip(
                              label: Text(condition),
                              selected: tempCondition == condition,
                              selectedColor: navy,
                              labelStyle: TextStyle(
                                color: tempCondition == condition
                                    ? Colors.white
                                    : navy,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) => setSheetState(
                                () => tempCondition = condition,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (cities.length > 1) ...[
                      sectionTitle('City'),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final city in cities)
                              ChoiceChip(
                                label: Text(city),
                                selected: tempCity == city,
                                selectedColor: navy,
                                labelStyle: TextStyle(
                                  color: tempCity == city ? Colors.white : navy,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) =>
                                    setSheetState(() => tempCity = city),
                              ),
                          ],
                        ),
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            final min = int.tryParse(
                              minController.text.replaceAll(
                                RegExp(r'[^0-9]'),
                                '',
                              ),
                            );
                            final max = int.tryParse(
                              maxController.text.replaceAll(
                                RegExp(r'[^0-9]'),
                                '',
                              ),
                            );
                            setState(() {
                              _sortOption = tempSort;
                              _conditionFilter = tempCondition;
                              _cityFilter = tempCity;
                              // Swap if the user typed min above max.
                              if (min != null && max != null && min > max) {
                                _minPrice = max;
                                _maxPrice = min;
                              } else {
                                _minPrice = min;
                                _maxPrice = max;
                              }
                            });
                            Navigator.pop(sheetContext);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: navy,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Apply Filters',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      minController.dispose();
      maxController.dispose();
    });
  }

  Future<void> _toggleFavorite(Laptop laptop) async {
    final added = Favourites.toggle(_favoriteKeys, laptop);
    setState(() {});
    await UserPreferences.saveFavouriteLaptops(_favoriteKeys);
    if (mounted) Favourites.showFeedback(context, added);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<Laptop>>(
        stream: _laptopsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: navy),
                  SizedBox(height: 14),
                  Text(
                    'Loading Laptops from Firestore...',
                    style: TextStyle(fontWeight: FontWeight.bold, color: navy),
                  ),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                margin: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0C000000), blurRadius: 10),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Failed to Load Laptops',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {});
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Retry Connection'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: navy,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final allLaptops = snapshot.data ?? [];
          final displayedLaptops = _filterLaptops(allLaptops);

          return RefreshIndicator(
            color: navy,
            onRefresh: () async {
              // Re-check seed data and force a fresh fetch; the stream
              // then rebuilds with the latest listings.
              await LaptopRepository.seedInitialDataIfEmpty();
              try {
                await LaptopRepository.getLaptops().timeout(
                  const Duration(seconds: 10),
                );
              } catch (_) {
                // Stream error state already covers failures.
              }
              if (mounted) setState(() {});
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Custom Unique Header Bar
                SliverToBoxAdapter(
                  child: _buildUniqueHeader(context, allLaptops),
                ),

                // Content Padding Block
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 16),

                      // Promotional Hero Showcase Card
                      _buildPromoHeroBanner(context),

                      const SizedBox(height: 18),

                      _buildRecentlyViewed(allLaptops),

                      // Category Filter Quick Bar Header
                      _buildCategoryHeaderSection(),

                      const SizedBox(height: 12),

                      // Horizontal Scrollable Category Filter Pills
                      _buildCategoryChipsRow(),

                      const SizedBox(height: 18),

                      // View Switcher & Result Count Header
                      _buildResultsActionBar(displayedLaptops.length),

                      const SizedBox(height: 14),

                      // Products Layout (Grid or List view)
                      if (displayedLaptops.isEmpty)
                        _buildEmptyState()
                      else if (_isGridView)
                        _buildLaptopsGrid(displayedLaptops)
                      else
                        _buildLaptopsList(displayedLaptops),

                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 10,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _bottomNavIndex,
          onTap: (index) async {
            if (index == 0) return;
            setState(() {
              _bottomNavIndex = index;
            });
            if (index == 1) {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CategoryLaptopsScreen(
                    categoryTitle: 'All',
                    categoryIcon: '',
                  ),
                ),
              );
            } else if (index == 2) {
              // Sell: only signed-in users can list a laptop.
              if (FirebaseAuth.instance.currentUser == null) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please log in to sell a laptop.'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              } else {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddProductScreen(),
                  ),
                );
              }
            } else if (index == 3) {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavouritesScreen(),
                ),
              );
              // Hearts may have changed on the Favourites screen.
              await _loadFavourites();
            } else if (index == 4) {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            }
            if (mounted) {
              setState(() {
                _bottomNavIndex = 0;
              });
            }
          },
          selectedItemColor: navy,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.category_rounded),
              label: 'Categories',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_rounded),
              label: 'Sell',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_rounded),
              label: 'Favourites',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  // 1. UNIQUE HEADER WITH GRADIENT MESH & SEARCH INTEGRATION
  Widget _buildUniqueHeader(BuildContext context, List<Laptop> allLaptops) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [navyDark, navy, Color(0xFF1B263B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.of(context).padding.top + 12,
        18,
        22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Brand Avatar & Action Icons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [cyanNeon, accentOrange],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: navyDark,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.laptop_mac_rounded,
                        color: cyanNeon,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Laptop',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: cyanNeon,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'HUB',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: navyDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Verified Marketplace',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: Colors.white70,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              // Action Buttons
              Row(
                children: [
                  _headerIconButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Sell Laptop',
                    badgeColor: accentOrange,
                    onPressed: () async {
                      if (FirebaseAuth.instance.currentUser == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please log in to sell a laptop.'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      } else {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddProductScreen(),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  const CartIconButton(),
                  const SizedBox(width: 8),
                  const NotificationBellButton(),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white30, width: 1.5),
                        shape: BoxShape.circle,
                      ),
                      child: const CircleAvatar(
                        radius: 16,
                        backgroundColor: Color(0xFF24476A),
                        child: Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Dynamic Title Greeting
          const Text(
            'Discover Your Next Tech Upgrade',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Explore certified pre-owned & brand new laptops',
            style: TextStyle(fontSize: 12, color: Colors.white70),
          ),

          const SizedBox(height: 16),

          // Floating Glass Search & Scanner Field
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                const Icon(Icons.search_rounded, color: cyanNeon, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: HomeSearchField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    onClear: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                      _searchFocusNode.requestFocus();
                    },
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: accentOrange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.tune_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        onPressed: () => _showSortSheet(allLaptops),
                        constraints: const BoxConstraints(
                          minWidth: 38,
                          minHeight: 38,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      if (_hasActiveFilters)
                        Positioned(
                          top: 5,
                          right: 5,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF00E5FF),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    bool hasBadge = false,
    Color? badgeColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            icon: Icon(icon, color: Colors.white, size: 19),
            tooltip: tooltip,
            onPressed: onPressed,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
          ),
          if (hasBadge)
            Positioned(
              top: 7,
              right: 7,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: badgeColor ?? cyanNeon,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // 2. PROMOTIONAL ASYMMETRIC BANNER
  Widget _buildPromoHeroBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navy, Color(0xFF1E4D7B), navyDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x25173B63),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background Tech Glow Pattern Accent
          Positioned(
            right: -20,
            bottom: -20,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cyanNeon.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [accentOrange, Color(0xFFFF8800)],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.bolt_rounded,
                                  color: Colors.white,
                                  size: 13,
                                ),
                                SizedBox(width: 2),
                                Text(
                                  'MEGA SALE',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Ends in 06h 45m',
                            style: TextStyle(
                              color: cyanNeon,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Up to 30% OFF on Top Laptops!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Inspected, tested with seller warranty & free shipping',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.laptop_mac_rounded, color: cyanNeon, size: 34),
                      SizedBox(height: 4),
                      Text(
                        'Verified',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 3. CATEGORY HEADER & ROW
  Widget _buildCategoryHeaderSection() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.category_rounded, size: 18, color: navy),
            SizedBox(width: 6),
            Text(
              'Browse Categories',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: navy,
              ),
            ),
          ],
        ),
        Text(
          'Tap to filter',
          style: TextStyle(
            fontSize: 11,
            color: Colors.black45,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChipsRow() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategoryIndex == index;
          final String title = cat['title'] as String;
          final IconData iconData = cat['icon'] as IconData;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategoryIndex = index;
              });
              UserPreferences.saveLastCategory(title);

              if (title != 'All' && title != 'Flash Sale') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CategoryLaptopsScreen(
                      categoryTitle: title,
                      categoryIcon: '',
                    ),
                  ),
                );
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [accentOrange, Color(0xFFFF8800)],
                      )
                    : null,
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? accentOrange : const Color(0xFFE2E8F0),
                  width: 1.2,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: accentOrange.withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [
                        const BoxShadow(
                          color: Color(0x08000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  Icon(
                    iconData,
                    size: 16,
                    color: isSelected ? Colors.white : accentOrange,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : navy,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // 4. ACTION BAR (RESULTS COUNT & VIEW TOGGLE)
  Widget _buildResultsActionBar(int count) {
    final title = _categories[_selectedCategoryIndex]['title'] as String;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: navy,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: navy.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count items',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
            ),
          ],
        ),

        // Grid / List View Toggle Switch
        Container(
          height: 34,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isGridView = true;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _isGridView ? navy : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(
                    Icons.grid_view_rounded,
                    size: 16,
                    color: _isGridView ? Colors.white : Colors.black45,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isGridView = false;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: !_isGridView ? navy : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(
                    Icons.view_list_rounded,
                    size: 16,
                    color: !_isGridView ? Colors.white : Colors.black45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 5. GRID VIEW OF UNIQUE CARDS (USING GRIDVIEW.BUILDER)
  Widget _buildLaptopsGrid(List<Laptop> laptops) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: laptops.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        // Responsive: 2 columns on phones, more on wide screens so cards
        // (and their pictures) never stretch into huge empty boxes.
        crossAxisCount: MediaQuery.of(context).size.width > 1000
            ? 4
            : MediaQuery.of(context).size.width > 640
            ? 3
            : 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 252,
      ),
      itemBuilder: (context, index) {
        final laptop = laptops[index];
        final isFav = _isFavourite(laptop);

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0C000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
            border: Border.all(color: const Color(0xFFE9EEF5)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Laptop Top Header Image Container
              Container(
                height: 132,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF8FAFC), Color(0xFFEEF2F6)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Stack(
                  children: [
                    // Badge Tag (Left top)
                    Positioned(
                      top: 4,
                      left: 6,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (laptop.isFlash)
                            Container(
                              margin: const EdgeInsets.only(right: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFF416C),
                                    Color(0xFFFF4B2B),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.local_fire_department_rounded,
                                    color: Colors.white,
                                    size: 9,
                                  ),
                                  SizedBox(width: 2),
                                  Text(
                                    'FLASH',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 7.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (laptop.badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: navyDark.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                laptop.badge!,
                                style: const TextStyle(
                                  color: cyanNeon,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Product Image (Larger & Centered, BoxFit.contain)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
                        child: LaptopImageWidget(
                          imagePath: laptop.image,
                          imageBytes: laptop.imageBytes,
                          fit: BoxFit.contain,
                          width: double.infinity,
                          height: 120,
                          label: laptop.brand,
                        ),
                      ),
                    ),

                    // Favorite Heart Button (Right top) — MUST stay after
                    // the image in the Stack so the full-width image does
                    // not cover its tap area.
                    Positioned(
                      top: 4,
                      right: 6,
                      child: FavouriteHeartButton(
                        isFavourite: isFav,
                        onToggle: () => _toggleFavorite(laptop),
                      ),
                    ),
                  ],
                ),
              ),

              // Laptop Info
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      laptop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF172B4D),
                      ),
                    ),
                    const SizedBox(height: 1.5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEBF3FA),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        laptop.specs,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                          color: navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),

                    if (laptop.originalPrice != null) ...[
                      Row(
                        children: [
                          Text(
                            laptop.originalPrice!,
                            style: const TextStyle(
                              fontSize: 8.5,
                              color: Colors.redAccent,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: Colors.redAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3,
                              vertical: 0.5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B00),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const Text(
                              'SALE',
                              style: TextStyle(
                                fontSize: 6,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                    ],

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          laptop.price,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF10B981),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3.5,
                            vertical: 0.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            laptop.brand,
                            style: const TextStyle(
                              fontSize: 7.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // View Details Button
                    SizedBox(
                      width: double.infinity,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [navy, Color(0xFF24476A)],
                          ),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: ElevatedButton(
                          onPressed: () => _openDetail(laptop),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'View Details',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 3),
                              Icon(Icons.arrow_forward_rounded, size: 11),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 6. LIST VIEW FOR ALTERNATIVE LAYOUT (USING LISTVIEW.BUILDER)
  Widget _buildLaptopsList(List<Laptop> laptops) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: laptops.length,
      itemBuilder: (context, index) {
        final laptop = laptops[index];
        final isFav = _isFavourite(laptop);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              // Image Thumbnail
              Container(
                width: 110,
                height: 105,
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(16),
                  ),
                ),
                padding: const EdgeInsets.all(8),
                child: LaptopImageWidget(
                  imagePath: laptop.image,
                  imageBytes: laptop.imageBytes,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                  label: laptop.brand,
                ),
              ),

              // Details Section
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              laptop.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF172B4D),
                              ),
                            ),
                          ),
                          FavouriteHeartButton(
                            isFavourite: isFav,
                            onToggle: () => _toggleFavorite(laptop),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${laptop.brand} • ${laptop.processor}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (laptop.originalPrice != null)
                        Row(
                          children: [
                            Text(
                              laptop.originalPrice!,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: Colors.redAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B00),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'SALE',
                                style: TextStyle(
                                  fontSize: 7.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      Text(
                        laptop.price,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF10B981),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          height: 28,
                          child: ElevatedButton(
                            onPressed: () => _openDetail(laptop),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: navy,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            child: const Text(
                              'View',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 7. EMPTY SEARCH STATE
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 50, color: Colors.black26),
          const SizedBox(height: 12),
          const Text(
            'No Laptops Found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Try searching for something else or change category',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black45),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _searchController.clear();
                _selectedCategoryIndex = 0;
              });
              _clearFilters();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}

/// Home search input. The controller and focus node are owned by the Home
/// screen state so they survive rebuilds while typing/filtering.
class HomeSearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const HomeSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const ValueKey('home-search-field'),
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: const InputDecoration(
              hintText: 'Search laptops (e.g. M1, i7, RTX)...',
              hintStyle: TextStyle(color: Colors.white54, fontSize: 12.5),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true,
            ),
          ),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return GestureDetector(
              onTap: onClear,
              child: const Icon(Icons.cancel, color: Colors.white60, size: 18),
            );
          },
        ),
      ],
    );
  }
}
