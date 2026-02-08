import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui';
import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';
import '../models/tarot_models.dart';
import '../services/api_service.dart';
import '../services/history_service.dart';
import 'result_screen.dart';
import '../widgets/particle_background.dart';

class ReadingScreen extends StatefulWidget {
  final String question;
  final DateTime? dateOfBirth;
  final String? userName;

  const ReadingScreen({
    super.key,
    required this.question,
    this.dateOfBirth,
    this.userName,
  });

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen>
    with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  final HistoryService _historyService = HistoryService();

  late AnimationController _breathingController;
  late Animation<double> _breathingAnimation;
  late AnimationController _shuffleController;

  int _currentPhase =
      0; // 0: Breathing, 1: Shuffle, 2: Spreading, 3: Selection, 4: Finalizing
  final List<int> _selectedIndices = [];
  bool _isApiLoading = false;
  TarotReading? _reading;
  String? _error;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _breathingAnimation = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );

    _shuffleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _startFlow();
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _shuffleController.dispose();
    super.dispose();
  }

  Future<void> _startFlow() async {
    // Phase 0: Breathing (4s)
    await Future.delayed(const Duration(seconds: 4));
    if (mounted) {
      setState(() => _currentPhase = 1);
    }
  }

  void _onShuffleComplete() {
    setState(() => _currentPhase = 2);
    // Phase 2: Spreading (Auto-advance after 1.5s)
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _currentPhase = 3);
      }
    });
  }

  void _fetchReading() {
    setState(() => _isApiLoading = true);
    _apiService
        .getReading(
          widget.question,
          dateOfBirth: widget.dateOfBirth,
          selectedCards: _selectedIndices,
          userName: widget.userName,
        )
        .then((reading) {
          if (mounted) {
            setState(() {
              _reading = reading;
              _isApiLoading = false;
            });
            _historyService.saveReading(
              widget.question,
              reading,
              userName: widget.userName,
            );
          }
        })
        .catchError((e) {
          if (mounted) {
            setState(() {
              _error = e.toString();
              _isApiLoading = false;
            });
          }
        });
  }

  void _onCardTap(int index) {
    setState(() {
      if (_selectedIndices.contains(index)) {
        _selectedIndices.remove(index);
      } else if (_selectedIndices.length < 3) {
        _selectedIndices.add(index);
        if (_selectedIndices.length == 3) {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              setState(() => _currentPhase = 4);
              _fetchReading();
            }
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                colors: [Color(0xFF2D1B4D), Color(0xFF121212)],
                radius: 1.2,
                center: Alignment.center,
              ),
            ),
          ),
          const ParticleBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 800),
                    child: _buildCurrentPhase(),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) _buildErrorOverlay(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white70),
            onPressed: () => Navigator.pop(context),
          ),
          if (widget.dateOfBirth != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: [
                  Text(
                    _getZodiacEmoji(widget.dateOfBirth!),
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.auto_awesome,
                    color: Color(0xFFFFD700),
                    size: 14,
                  ),
                ],
              ),
            ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  String _getZodiacEmoji(DateTime dt) {
    final day = dt.day;
    final month = dt.month;
    if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) return "♈";
    if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) return "♉";
    if ((month == 5 && day >= 21) || (month == 6 && day <= 20)) return "♊";
    if ((month == 6 && day >= 21) || (month == 7 && day <= 22)) return "♋";
    if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) return "♌";
    if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) return "♍";
    if ((month == 9 && day >= 23) || (month == 10 && day <= 22)) return "♎";
    if ((month == 10 && day >= 23) || (month == 11 && day <= 21)) return "♏";
    if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) return "♐";
    if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) return "♑";
    if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) return "♒";
    return "♓";
  }

  Widget _buildCurrentPhase() {
    switch (_currentPhase) {
      case 0:
        return _buildBreathingPhase();
      case 1:
        return _buildShufflePhase();
      case 2:
        return _buildSpreadingPhase();
      case 3:
        return _buildSelectionPhase();
      case 4:
        return _buildFinalizingPhase();
      default:
        return const SizedBox();
    }
  }

  Widget _buildBreathingPhase() {
    return Center(
      key: const ValueKey(0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ScaleTransition(
            scale: _breathingAnimation,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF673AB7).withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
                border: Border.all(color: Colors.white24, width: 1),
              ),
              child: const Center(
                child: Icon(
                  Icons.auto_awesome,
                  color: Colors.white54,
                  size: 40,
                ),
              ),
            ),
          ),
          const SizedBox(height: 60),
          Text(
            'Hít vào... Thở ra...',
            style: GoogleFonts.cinzel(
              color: Colors.white,
              fontSize: 22,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tĩnh tâm và nghĩ về câu hỏi của bạn',
            style: TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildShufflePhase() {
    return Center(
      key: const ValueKey(1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'CHẠM ĐỂ TRÁO BÀI',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Truyền năng lượng của bạn vào bộ bài',
            style: TextStyle(color: Colors.white38, fontSize: 13),
          ),
          const SizedBox(height: 60),
          GestureDetector(
            onTap: () {
              if (!_shuffleController.isAnimating) {
                _shuffleController
                    .forward(from: 0)
                    .then((_) => _onShuffleComplete());
              }
            },
            child: AnimatedBuilder(
              animation: _shuffleController,
              builder: (context, child) {
                return SizedBox(
                  height: 200,
                  width: 300,
                  child: Stack(
                    alignment: Alignment.center,
                    children: List.generate(5, (index) {
                      final double progress = _shuffleController.value;
                      final double offset =
                          math.sin(progress * math.pi * 2 + (index * 0.5)) *
                          100 *
                          (1 - progress);
                      final double rotation =
                          math.cos(progress * math.pi * 2 + (index * 0.5)) *
                          0.5 *
                          (1 - progress);

                      return Transform.translate(
                        offset: Offset(offset, 0),
                        child: Transform.rotate(
                          angle: rotation,
                          child: _buildMiniCard(),
                        ),
                      );
                    }),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpreadingPhase() {
    return Center(
      key: const ValueKey(2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'ĐANG TRẢI BÀI...',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 6,
            ),
          ),
          const SizedBox(height: 60),
          SizedBox(
            height: 200,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: List.generate(7, (index) {
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 500 + (index * 100)),
                  curve: Curves.easeOutBack,
                  builder: (context, value, child) {
                    final double finalOffset = (index - 3) * 45.0;
                    return Transform.translate(
                      offset: Offset(finalOffset * value, 0),
                      child: Transform.rotate(
                        angle: (index - 3) * 0.15 * value,
                        child: _buildMiniCard(),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniCard() {
    return Container(
      width: 70,
      height: 120,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1135),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFFFD700).withValues(alpha: 0.3),
          width: 1.5,
        ),
        image: const DecorationImage(
          image: AssetImage('assets/images/card_back.png'),
          fit: BoxFit.cover,
          opacity: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionPhase() {
    return Center(
      key: const ValueKey(1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'HÃY CHỌN 3 LÁ BÀI',
            style: GoogleFonts.cinzelDecorative(
              color: const Color(0xFFFFD700),
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Dòng năng lượng đang dẫn lối bạn (${_selectedIndices.length}/3)',
            style: const TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 48),

          // Simplified card deck spread
          SizedBox(
            height: 350,
            width: double.infinity,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: List.generate(7, (index) {
                final isSelected = _selectedIndices.contains(index);
                final offset = (index - 3) * 45.0;
                final rotation = (index - 3) * 0.15;
                final screenWidth = MediaQuery.of(context).size.width;
                const cardWidth = 80.0;

                return AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  left: (screenWidth / 2 - cardWidth / 2) + offset,
                  top: isSelected ? -40 : 0,
                  child: Transform.rotate(
                    angle: rotation,
                    child: GestureDetector(
                      onTap: () => _onCardTap(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: cardWidth,
                        height: 140,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF673AB7)
                              : const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFFFD700)
                                : Colors.white24,
                            width: 2,
                          ),
                          image: const DecorationImage(
                            image: AssetImage('assets/images/card_back.png'),
                            fit: BoxFit.cover,
                            opacity: 0.8,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.star,
                            color: Colors.white10,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalizingPhase() {
    return Center(
      key: const ValueKey(2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _isApiLoading
              ? Column(
                  children: [
                    const SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        color: Color(0xFFFFD700),
                        strokeWidth: 2,
                      ),
                    ),
                    const SizedBox(height: 48),
                    Text(
                      'ĐANG KẾT NỐI VỚI NĂNG LƯỢNG VŨ TRỤ...',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cinzel(
                        color: const Color(0xFFFFD700),
                        fontSize: 18,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Các vì sao đang định hình thông điệp dành cho bạn',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white38, fontSize: 13),
                    ),
                  ],
                )
              : Column(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 100,
                      color: Color(0xFFFFD700),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'PHƯƠNG ÁN ĐÃ THÀNH HÌNH',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cinzel(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 64),
                    ElevatedButton(
                      onPressed: () {
                        if (_reading != null) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ResultScreen(reading: _reading!),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF673AB7),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 48,
                          vertical: 20,
                        ),
                      ),
                      child: const Text('LẬT BÀI & GIẢI MÃ'),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildErrorOverlay() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          margin: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 60,
              ),
              const SizedBox(height: 24),
              const Text(
                'KIẾT TINH BỊ GIÁN ĐOẠN',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('QUAY LẠI'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
