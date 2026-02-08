import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';
import '../models/tarot_models.dart';
import '../services/api_service.dart';
import '../widgets/particle_background.dart';

class ResultScreen extends StatefulWidget {
  final TarotReading reading;

  const ResultScreen({super.key, required this.reading});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late List<bool> _isFlipped;
  bool _showInterpretation = false;

  @override
  void initState() {
    super.initState();
    _isFlipped = List.generate(widget.reading.cards.length, (index) => false);
  }

  void _flipCard(int index) {
    if (_isFlipped[index]) return;

    setState(() {
      _isFlipped[index] = true;
      _showInterpretation = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.secondary;
    final ApiService apiService = ApiService();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'GIẢI MÃ VẬN MỆNH',
          style: GoogleFonts.cinzel(fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2D1B4D), Color(0xFF121212)],
          ),
        ),
        child: Stack(
          children: [
            const ParticleBackground(),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          const Text(
                            'CÁC LÁ BÀI CỦA BẠN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white38,
                              letterSpacing: 4,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),

                    // Horizontal Cards
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Container(
                        constraints: BoxConstraints(
                          minWidth: MediaQuery.of(context).size.width,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(widget.reading.cards.length, (
                            index,
                          ) {
                            String label;
                            if (widget.reading.cards.length == 1) {
                              label = 'THÔNG ĐIỆP CHÍNH';
                            } else if (widget.reading.cards.length == 3) {
                              label = ['QUÁ KHỨ', 'HIỆN TẠI', 'VỊ LAI'][index];
                            } else {
                              label = 'LÁ BÀI ${index + 1}';
                            }
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    label,
                                    style: GoogleFonts.cinzel(
                                      color: const Color(
                                        0xFFFFD700,
                                      ).withValues(alpha: 0.6),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildFlipCard(
                                    index,
                                    apiService,
                                    accentColor,
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Sequential Interpretation
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 800),
                        opacity: _showInterpretation ? 1.0 : 0.0,
                        child: _showInterpretation
                            ? _buildInterpretation(theme, accentColor)
                            : _buildWaitingText(),
                      ),
                    ),

                    const SizedBox(height: 60),
                    if (_showInterpretation)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.popUntil(
                            context,
                            (route) => route.isFirst,
                          ),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('BẮT ĐẦU LẠI'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 48,
                              vertical: 20,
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
      ),
    );
  }

  Widget _buildFlipCard(int index, ApiService apiService, Color accentColor) {
    final card = widget.reading.cards[index];

    return GestureDetector(
      onTap: () => _flipCard(index),
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 0, end: _isFlipped[index] ? 180 : 0),
        duration: const Duration(milliseconds: 600),
        builder: (context, double value, child) {
          final isBack = value < 90;
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(value * math.pi / 180),
            alignment: Alignment.center,
            child: isBack
                ? _buildCardBack()
                : Transform(
                    transform: Matrix4.identity()..rotateY(math.pi),
                    alignment: Alignment.center,
                    child: _buildCardFront(card, apiService, accentColor),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildCardBack() {
    return Container(
      width: 130,
      height: 220,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1135),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFD700).withValues(alpha: 0.3),
          width: 2,
        ),
        image: const DecorationImage(
          image: AssetImage('assets/images/card_back.png'),
          fit: BoxFit.cover,
          opacity: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
    );
  }

  Widget _buildCardFront(
    TarotCard card,
    ApiService apiService,
    Color accentColor,
  ) {
    return Container(
      width: 140,
      height: 230,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: NetworkImage(apiService.getImageUrl(card.img)),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Text(
              card.name.toUpperCase(),
              textAlign: TextAlign.center,
              style: GoogleFonts.cinzel(
                color: const Color(0xFFFFD700),
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterpretation(ThemeData theme, Color accentColor) {
    // Progressive reveal logic:
    // We try to split the interpretation into sections and show only what's relevant to flipped cards.
    String displayContent = widget.reading.interpretation;

    if (!_isFlipped.every((f) => f)) {
      // If not all flipped, we might want to "teaser" or show only parts.
      // For now, let's keep it simple: show the whole thing but maybe highlight the current card's section?
      // Or better: show "Đang lật mở các bí mật..." until all are flipped?
      // Actually, a better "sequential" feel is:
      // Case 1 flipped: Show intro + Card 1 section
      // Case 2 flipped: Show intro + Card 1 + Card 2 section
      // ...
      // But parsing Markdown perfectly is hard. Let's show a "Năng lượng đang dần hiện hữu..." message if not all flipped.
      return _buildGuidedWaitingText();
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF673AB7).withValues(alpha: 0.05),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: MarkdownBody(
        data: displayContent,
        styleSheet: MarkdownStyleSheet(
          p: theme.textTheme.bodyLarge?.copyWith(height: 1.8),
          h1: theme.textTheme.headlineSmall?.copyWith(
            color: const Color(0xFFFFD700),
            fontWeight: FontWeight.bold,
            height: 2,
          ),
          h2: theme.textTheme.titleLarge?.copyWith(
            color: const Color(0xFFFFD700),
            fontWeight: FontWeight.bold,
            height: 1.8,
          ),
          h3: theme.textTheme.titleMedium?.copyWith(
            color: accentColor,
            fontWeight: FontWeight.bold,
          ),
          listBullet: TextStyle(color: accentColor),
        ),
      ),
    );
  }

  Widget _buildGuidedWaitingText() {
    int flippedCount = _isFlipped.where((f) => f).length;
    String message = "Hãy lật mở các lá bài để giải mã thông điệp";
    if (flippedCount == 1) {
      message = "Lá bài đầu tiên đã hé lộ một phần quá khứ...";
    }
    if (flippedCount == 2) {
      message = "Hiện tại đang dần trở nên rõ nét hơn...";
    }

    return Column(
      children: [
        const SizedBox(height: 20),
        SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            value: flippedCount / 3,
            color: const Color(0xFFFFD700),
            backgroundColor: Colors.white10,
            strokeWidth: 2,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          message,
          textAlign: TextAlign.center,
          style: GoogleFonts.cinzel(
            color: Colors.white70,
            fontSize: 14,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "($flippedCount/3 lá đã được lật)",
          style: const TextStyle(color: Colors.white10, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildWaitingText() {
    return const Column(
      children: [
        Icon(Icons.touch_app, color: Colors.white24, size: 40),
        SizedBox(height: 16),
        Text(
          'Hãy chạm vào từng lá bài để lật mở bí mật',
          style: TextStyle(color: Colors.white38, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }
}
