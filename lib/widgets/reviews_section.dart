import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../login_screen.dart';
import '../models/laptop.dart';
import '../services/marketplace_logic.dart';

/// Ratings & reviews for one listing, stored in Firestore `reviews`.
/// One review per user per laptop (document id is laptopKey + uid, so
/// submitting again updates the user's own review).
class ReviewsSection extends StatefulWidget {
  final Laptop laptop;

  const ReviewsSection({super.key, required this.laptop});

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  static const Color navy = Color(0xFF173B63);
  int _myStars = 5;
  final _commentController = TextEditingController();
  bool _submitting = false;

  String get _laptopKey => MarketplaceLogic.laptopKey(
        id: widget.laptop.id,
        name: widget.laptop.name,
      );

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Widget _stars(double value, {double size = 18}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = value >= i + 1;
        final half = !filled && value >= i + 0.5;
        return Icon(
          filled
              ? Icons.star_rounded
              : half
                  ? Icons.star_half_rounded
                  : Icons.star_border_rounded,
          size: size,
          color: const Color(0xFFF59E0B),
        );
      }),
    );
  }

  Future<void> _submitReview() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _submitting = true);
    try {
      await FirebaseFirestore.instance
          .collection('reviews')
          .doc('${_laptopKey}__${user.uid}')
          .set({
        'laptopKey': _laptopKey,
        'laptopId': widget.laptop.id ?? '',
        'laptopName': widget.laptop.name,
        'userId': user.uid,
        'userEmail': user.email ?? '',
        'rating': _myStars,
        'comment': _commentController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      _commentController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thanks! Your review was saved.'),
            backgroundColor: Color(0xFF059669),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Review could not be saved. Reviews may not be enabled yet: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.star_rate_rounded, size: 18, color: navy),
            SizedBox(width: 6),
            Text(
              'Ratings & Reviews',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: navy),
            ),
          ],
        ),
        const SizedBox(height: 10),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('reviews')
              .where('laptopKey', isEqualTo: _laptopKey)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                    child: CircularProgressIndicator(color: navy)),
              );
            }
            if (snapshot.hasError) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: const Text(
                  'Reviews could not be loaded right now. '
                  'They will appear here once review storage is enabled.',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF92400E)),
                ),
              );
            }
            final docs = [...(snapshot.data?.docs ?? [])]
              ..sort((a, b) {
                final at = a.data()['createdAt'];
                final bt = b.data()['createdAt'];
                final aDate = at is Timestamp ? at.toDate() : DateTime(2000);
                final bDate = bt is Timestamp ? bt.toDate() : DateTime(2000);
                return bDate.compareTo(aDate);
              });
            final ratings =
                docs.map((d) => (d.data()['rating'] as num?) ?? 0).toList();
            final average = MarketplaceLogic.ratingAverage(ratings);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (docs.isEmpty)
                  const Text(
                    'No reviews yet. Be the first to rate this laptop.',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  )
                else ...[
                  Row(
                    children: [
                      _stars(average, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        '${average.toStringAsFixed(1)} '
                        '(${docs.length} review${docs.length == 1 ? '' : 's'})',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: navy),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final doc in docs.take(10))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    ((doc.data()['userEmail'] ?? '')
                                            .toString()
                                            .isEmpty)
                                        ? 'Laptop Hub user'
                                        : doc.data()['userEmail'].toString(),
                                    style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: navy),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                _stars(
                                  ((doc.data()['rating'] as num?) ?? 0)
                                      .toDouble(),
                                  size: 15,
                                ),
                              ],
                            ),
                            if ((doc.data()['comment'] ?? '')
                                .toString()
                                .isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                doc.data()['comment'].toString(),
                                style: const TextStyle(
                                    fontSize: 13, color: Color(0xFF334155)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        if (user == null)
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
            icon: const Icon(Icons.login_rounded, size: 18, color: navy),
            label: const Text('Log in to write a review',
                style: TextStyle(color: navy, fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rate this laptop',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: navy)),
                const SizedBox(height: 6),
                Row(
                  children: List.generate(5, (i) {
                    return IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        i < _myStars
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 30,
                        color: const Color(0xFFF59E0B),
                      ),
                      onPressed: () => setState(() => _myStars = i + 1),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _commentController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Write your review (optional)...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submitReview,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(_submitting ? 'Saving...' : 'Submit Review'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
