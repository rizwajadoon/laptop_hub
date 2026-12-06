import 'package:flutter/material.dart';
import 'models/laptop_repository.dart';
import 'laptop_detail_screen.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});

  static const Color navy = Color(0xFF173B63);
  static const Color navyDark = Color(0xFF0D1B2A);
  static const Color cyanNeon = Color(0xFF00E5FF);

  @override
  Widget build(BuildContext context) {
    final laptops = LaptopRepository.laptops;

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
                colors: [
                  Color(0xFF0D1B2A),
                  Color(0xFF173B63),
                  Color(0xFF1B263B),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
          ),

          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
          ),

          title: const Text(
            'My Listings',
            style: TextStyle(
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

          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF173B63),
                  Color(0xFF24476A),
                ],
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
                        'Your Active Product Listings',
                        style: TextStyle(
                          color: Colors.cyanAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        'Total Listings (${laptops.length})',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Manage and view all your posted laptops.',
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
                    Icons.laptop_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Empty State
          if (laptops.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),

              child: const Column(
                children: [
                  Icon(
                    Icons.laptop_outlined,
                    size: 50,
                    color: Colors.black26,
                  ),

                  SizedBox(height: 12),

                  Text(
                    'No Listings Yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),

                  SizedBox(height: 4),

                  Text(
                    'Tap the + button on Home to add your first laptop listing',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black45,
                    ),
                  ),
                ],
              ),
            )

          // Laptop Grid
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: laptops.length,

              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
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

                      // Laptop Image
                      Container(
                        height: 78,
                        width: double.infinity,

                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFFF8FAFC),
                              Color(0xFFEEF2F6),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),

                        child: Stack(
                          children: [

                            // Badge
                            Positioned(
                              top: 4,
                              left: 6,

                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (laptop.badge != null)
                                    Container(
                                      padding:
                                      const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1.5,
                                      ),

                                      decoration: BoxDecoration(
                                        color: navyDark.withValues(
                                          alpha: 0.85,
                                        ),
                                        borderRadius:
                                        BorderRadius.circular(5),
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

                            // Image
                            Center(
                              child: Padding(
                                padding:
                                const EdgeInsets.fromLTRB(6, 6, 6, 2),

                                child: laptop.imageBytes != null
                                    ? Image.memory(
                                  laptop.imageBytes!,
                                  fit: BoxFit.contain,
                                  height: 58,
                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.laptop_mac_rounded,
                                      size: 40,
                                      color: navy,
                                    );
                                  },
                                )
                                    : Image.asset(
                                  laptop.image,
                                  fit: BoxFit.contain,
                                  height: 58,
                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.laptop_mac_rounded,
                                      size: 40,
                                      color: navy,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Laptop Information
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

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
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
                                    color: Colors.amber.withValues(
                                      alpha: 0.15,
                                    ),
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
                                    colors: [
                                      navy,
                                      Color(0xFF24476A),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(5),
                                ),

                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            LaptopDetailsScreen(
                                              laptop: laptop,
                                            ),
                                      ),
                                    );
                                  },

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
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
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
}