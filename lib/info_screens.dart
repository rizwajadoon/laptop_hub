import 'package:flutter/material.dart';
import 'widgets/order_card.dart';

const Color _navy = Color(0xFF173B63);

Widget _page(String title, List<Widget> children) {
  return Scaffold(
    backgroundColor: const Color(0xFFF5F6F8),
    appBar: laptopHubAppBar(title),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: children,
    ),
  );
}

Widget _heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w900, color: _navy),
      ),
    );

Widget _body(String text) => Text(
      text,
      style: const TextStyle(fontSize: 13.5, height: 1.55, color: Color(0xFF334155)),
    );

Widget _card(List<Widget> children) => Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );

/// Help centre with the questions buyers and sellers actually ask.
class HelpFaqScreen extends StatelessWidget {
  const HelpFaqScreen({super.key});

  static const _faqs = <(String, String)>[
    (
      'How do I buy a laptop?',
      'Open any laptop, check its specifications, condition and reviews, '
          'then tap Place Order Now. Fill in your delivery details, choose a '
          'payment method and confirm. Your order appears in Profile > '
          'My Orders with its status timeline.'
    ),
    (
      'How do I sell my laptop?',
      'Log in, tap Sell, and add your laptop with clear photos, honest '
          'condition, price and your city and phone number so buyers can '
          'reach you. Manage, edit or delete it anytime from Profile > '
          'My Listings.'
    ),
    (
      'How does payment work?',
      'You can choose Cash on Delivery / Pay on Meetup, JazzCash, '
          'EasyPaisa, Bank Transfer, or card. Please note: card payment in '
          'this app is a demo only and no real money is charged. '
          'JazzCash, EasyPaisa and bank payments are recorded as '
          '"Pending Verification" — always confirm payment with the seller '
          'before handing over or shipping a laptop.'
    ),
    (
      'How do I chat with a seller?',
      'Open the laptop and tap Chat. Chat works on listings posted by '
          'registered sellers. For featured listings without a seller '
          'account, place an order and the seller will contact you. All '
          'your conversations are in Profile > Chats.'
    ),
    (
      'Can I cancel an order?',
      'Yes. While your order is Placed or Confirmed (before it ships), '
          'open Profile > My Orders and tap Cancel Order.'
    ),
    (
      'I forgot my password. What should I do?',
      'On the login screen, enter your email and tap Forgot Password. '
          'A password reset email will be sent to you.'
    ),
    (
      'How do I stay safe when buying?',
      'Meet the seller in a public place, check the laptop properly '
          '(screen, keyboard, battery, ports) before paying, and never '
          'share OTP codes or send advance payment to strangers.'
    ),
    (
      'How do I report a listing?',
      'Open the laptop, tap Report Listing, choose a reason and submit. '
          'Reports help keep Laptop Hub trustworthy.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _page('Help & FAQ', [
      _card([
        const Row(
          children: [
            Icon(Icons.help_outline_rounded, color: _navy),
            SizedBox(width: 8),
            Text('How can we help?',
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w900, color: _navy)),
          ],
        ),
        const SizedBox(height: 6),
        _body(
            'Answers to common questions about buying, selling, payments, '
            'chat and safety on Laptop Hub.'),
      ]),
      const SizedBox(height: 14),
      for (final (question, answer) in _faqs)
        Card(
          color: Colors.white,
          elevation: 1,
          margin: const EdgeInsets.only(bottom: 10),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ExpansionTile(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            title: Text(question,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: _navy, fontSize: 14)),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _body(answer),
                ),
              ),
            ],
          ),
        ),
    ]);
  }
}

/// About Laptop Hub.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page('About Laptop Hub', [
      _card([
        const Center(
          child: CircleAvatar(
            radius: 34,
            backgroundColor: _navy,
            child: Icon(Icons.laptop_mac_rounded,
                color: Colors.white, size: 36),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text('Laptop Hub',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900, color: _navy)),
        ),
        const Center(
          child: Text('Your Trusted Used Laptop Marketplace',
              style: TextStyle(color: Colors.black54, fontSize: 13)),
        ),
        _heading('What is Laptop Hub?'),
        _body(
            'Laptop Hub is a marketplace for buying and selling used '
            'laptops. Students and professionals can browse laptops by '
            'category, compare prices and specifications, chat with '
            'sellers, read reviews, save favourites and place orders with '
            'multiple payment options. Sellers can post their own laptops '
            'with photos, city and contact details, and manage everything '
            'from My Listings.'),
        _heading('Features'),
        _body(
            '• Search, category, price, condition and city filters\n'
            '• In-app chat between buyers and sellers\n'
            '• Ratings and reviews on every listing\n'
            '• Favourites, recently viewed and dark mode\n'
            '• Order tracking with status timeline and cancellation\n'
            '• Cash on Delivery, JazzCash, EasyPaisa, bank transfer and '
            'demo card payment options\n'
            '• Report listing for a safer marketplace'),
        _heading('About this project'),
        _body(
            'Laptop Hub was developed as a Software Engineering academic '
            'project at COMSATS University Islamabad, Abbottabad Campus, '
            'for the Mobile Application Development course. It is built '
            'with Flutter and Firebase (Authentication and Cloud '
            'Firestore).'),
        _heading('Developer'),
        _body('Rizwa Jadoon — Software Engineering student and Flutter '
            'developer.'),
        const SizedBox(height: 16),
        const Center(
          child: Text('Laptop Hub • Version 1.0.0',
              style: TextStyle(color: Colors.black45, fontSize: 12)),
        ),
      ]),
    ]);
  }
}

/// Terms of use and privacy information, written for this app.
class TermsPrivacyScreen extends StatelessWidget {
  const TermsPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page('Terms & Privacy', [
      _card([
        const Text('Terms of Use',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w900, color: _navy)),
        _heading('1. Using Laptop Hub'),
        _body(
            'Laptop Hub lets registered users post used laptops for sale '
            'and lets buyers browse, chat and place orders. By using the '
            'app you agree to provide correct information, post only '
            'laptops you own or are allowed to sell, and describe their '
            'condition honestly.'),
        _heading('2. Listings and orders'),
        _body(
            'Sellers are responsible for their listings, prices and the '
            'actual condition of the laptop. Buyers should check the '
            'laptop before paying. An order can be cancelled by the buyer '
            'while it is Placed or Confirmed. Laptop Hub may remove '
            'listings that are reported or that break these terms.'),
        _heading('3. Payments — please read'),
        _body(
            'Card payment in this app is a demo only: no real money is '
            'charged and only the last 4 digits of the card are stored '
            'with the order. JazzCash, EasyPaisa and bank transfer '
            'payments are recorded as "Pending Verification"; no real '
            'payment gateway is connected, so buyers and sellers must '
            'confirm payment directly with each other. Cash on Delivery '
            'and Pay on Meetup are settled in person.'),
        _heading('4. Safety'),
        _body(
            'Meet in a public place, inspect the laptop before paying, '
            'and never share OTP codes, passwords or advance payments '
            'with strangers. Report suspicious listings from the laptop '
            'page.'),
        const SizedBox(height: 10),
        const Divider(),
        const Text('Privacy',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w900, color: _navy)),
        _heading('What we store'),
        _body(
            'Your account email and name (Firebase Authentication), the '
            'listings you post (including the city and phone number you '
            'choose to add), your orders and payment method choice, chat '
            'messages, reviews and reports. Favourites, recently viewed '
            'laptops and dark mode preference are stored only on your '
            'device.'),
        _heading('What we never store'),
        _body(
            'Your password is handled by Firebase Authentication and is '
            'never stored in the app database. Full card numbers and CVV '
            'codes are never stored — only the last 4 digits for demo '
            'card orders.'),
        _heading('Your choices'),
        _body(
            'You can edit or delete your listings anytime from My '
            'Listings, cancel pending orders from My Orders, and sign '
            'out from Profile. Contact details you add to a listing are '
            'visible to buyers so they can reach you.'),
        const SizedBox(height: 16),
        const Center(
          child: Text('Laptop Hub • Version 1.0.0',
              style: TextStyle(color: Colors.black45, fontSize: 12)),
        ),
      ]),
    ]);
  }
}
