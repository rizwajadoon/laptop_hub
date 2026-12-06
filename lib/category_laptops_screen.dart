import 'package:flutter/material.dart';
import 'models/laptop.dart';
import 'models/laptop_repository.dart';
import 'laptop_detail_screen.dart';

class CategoryLaptopsScreen extends StatefulWidget {
  final String categoryTitle;
  final String categoryIcon;

  const CategoryLaptopsScreen({
    super.key,
    required this.categoryTitle,
    required this.categoryIcon,
  });

  @override
  State<CategoryLaptopsScreen> createState() => _CategoryLaptopsScreenState();
}

class _CategoryLaptopsScreenState extends State<CategoryLaptopsScreen> {
  late String _selectedCategory;

  static const Color navy = Color(0xFF173B63);
  static const Color navyDark = Color(0xFF0D1B2A);
  static const Color accentOrange = Color(0xFFFF6B00);
  static const Color cyanNeon = Color(0xFF00E5FF);

  final List<Map<String, dynamic>> _categories = const [
    {'icon': Icons.stars_rounded, 'title': 'All'},
    {'icon': Icons.local_fire_department_rounded, 'title': 'Flash Sale'},
    {'icon': Icons.sports_esports_rounded, 'title': 'Gaming Laptops'},
    {'icon': Icons.laptop_mac_rounded, 'title': 'MacBooks'},
    {'icon': Icons.work_rounded, 'title': 'Business'},
    {'icon': Icons.verified_rounded, 'title': 'Refurbished'},
  ];

  // Shared In-Memory Repository
  List<Laptop> get _allLaptops => LaptopRepository.laptops;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categoryTitle.isNotEmpty ? widget.categoryTitle : 'All';
  }

  List<Laptop> get _filteredLaptops {
    return _allLaptops.where((laptop) {
      if (_selectedCategory == 'All') return true;
      if (_selectedCategory == 'Flash Sale') return laptop.isFlash;
      return laptop.category == _selectedCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final laptops = _filteredLaptops;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          centerTitle: true,
          elevation: 6,
          shadowColor: const Color(0x40000000),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D1B2A), Color(0xFF173B63), Color(0xFF1B263B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
          title: Text(
            _selectedCategory,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
              fontSize: 18,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Category Banner Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF173B63), Color(0xFF24476A)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x29173B63),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Exclusive Marketplace Collection',
                        style: TextStyle(
                          color: Colors.cyanAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_selectedCategory (${laptops.length} Available)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Inspected, tested with warranty & best prices.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.laptop_mac_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Horizontal Category Filter Pills (so user can browse all categories)
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat['title'];
                final String title = cat['title'] as String;
                final IconData iconData = cat['icon'] as IconData;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = title;
                    });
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
                        color: isSelected
                            ? accentOrange
                            : const Color(0xFFE2E8F0),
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
          ),

          const SizedBox(height: 18),

          // Laptops Grid List or Empty State
          if (laptops.isEmpty)
            _buildEmptyState()
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: laptops.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 195,
              ),
              itemBuilder: (context, index) {
                final laptop = laptops[index];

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
                    border: Border.all(
                      color: const Color(0xFFE9EEF5),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Laptop Top Header Image Container
                      Container(
                        height: 88,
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
                              top: 6,
                              left: 6,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (laptop.isFlash)
                                    Container(
                                      margin: const EdgeInsets.only(right: 4),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.local_fire_department_rounded,
                                            color: Colors.white,
                                            size: 10,
                                          ),
                                          SizedBox(width: 2),
                                          Text(
                                            'FLASH',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 8,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (laptop.badge != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: navyDark.withValues(alpha: 0.85),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        laptop.badge!,
                                        style: const TextStyle(
                                          color: cyanNeon,
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // Favorite Heart Button (Right top)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: GestureDetector(
                                onTap: () {},
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    shape: BoxShape.circle,
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x1A000000),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.favorite_border_rounded,
                                    size: 15,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),

                            // Product Image (Larger & Centered, BoxFit.contain)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
                                child: laptop.imageBytes != null
                                    ? Image.memory(
                                        laptop.imageBytes!,
                                        fit: BoxFit.contain,
                                        height: 68,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(
                                            Icons.laptop_mac_rounded,
                                            size: 45,
                                            color: navy,
                                          );
                                        },
                                      )
                                    : Image.asset(
                                        laptop.image,
                                        fit: BoxFit.contain,
                                        height: 68,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(
                                            Icons.laptop_mac_rounded,
                                            size: 45,
                                            color: navy,
                                          );
                                        },
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Laptop Info (Compact, wrapping content naturally without Expanded)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              laptop.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF172B4D),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEBF3FA),
                                borderRadius: BorderRadius.circular(4),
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
                            const SizedBox(height: 4),

                            if (laptop.originalPrice != null) ...[
                              Row(
                                children: [
                                  Text(
                                    laptop.originalPrice!,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: Colors.redAccent,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: Colors.redAccent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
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
                                        fontSize: 6.5,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                            ],

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  laptop.price,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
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

                            const SizedBox(height: 6),

                            // Unique Action Button
                            SizedBox(
                              width: double.infinity,
                              height: 26,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [navy, Color(0xFF24476A)],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            LaptopDetailsScreen(laptop: laptop),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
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
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 11,
                                      ),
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
            ),
        ],
      ),
    );
  }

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
          const Icon(
            Icons.search_off_rounded,
            size: 50,
            color: Colors.black26,
          ),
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
            'No laptops available in this category yet',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black45),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _selectedCategory = 'All';
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('View All Categories'),
          ),
        ],
      ),
    );
  }
}
