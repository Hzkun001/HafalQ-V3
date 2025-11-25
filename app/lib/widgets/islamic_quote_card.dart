import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class IslamicQuoteCard extends StatefulWidget {
  const IslamicQuoteCard({super.key});

  @override
  State<IslamicQuoteCard> createState() => _IslamicQuoteCardState();
}

class _IslamicQuoteCardState extends State<IslamicQuoteCard>
    with SingleTickerProviderStateMixin {
  late Map<String, String> _selectedQuote;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  final List<Map<String, String>> _quotes = [
    {
      'quote': 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
      'arti': 'Sesungguhnya bersama kesulitan ada kemudahan. (QS. Al-Insyirah: 6)'
    },
    {
      'quote': 'إِنَّ اللَّهَ مَعَ الصَّابِرِينَ',
      'arti': 'Sesungguhnya Allah bersama orang-orang yang sabar. (QS. Al-Baqarah: 153)'
    },
    {
      'quote': 'وَذَكِّرْ فَإِنَّ الذِّكْرَى تَنفَعُ الْمُؤْمِنِينَ',
      'arti': 'Berilah peringatan, karena peringatan itu bermanfaat bagi orang-orang beriman. (QS. Adz-Dzariyat: 55)'
    },
  ];

  @override
  void initState() {
    super.initState();
    final random = Random();
    _selectedQuote = _quotes[random.nextInt(_quotes.length)];

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 32),
            padding: EdgeInsets.all(isSmall ? 16 : 22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.22),
                  Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.24),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.format_quote, color: Theme.of(context).colorScheme.onPrimaryContainer, size: isSmall ? 22 : 26),
                const SizedBox(height: 12),
                Text(
                  _selectedQuote['quote']!,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFamily: 'Amiri',
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontSize: isSmall ? 20 : 24,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  _selectedQuote['arti']!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
