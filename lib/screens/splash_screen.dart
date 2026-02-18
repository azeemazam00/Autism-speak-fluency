import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacementNamed(context, '/login');
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2A52BE),
              Color(0xFF1E90FF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Background decorative elements
            _buildBackgroundElements(context),

            // Main content
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Animated Logo Container
                  _buildSpeechLogo(),
                  const SizedBox(height: 40),

                  // Professional Title
                  _buildProfessionalTitle(),
                  const SizedBox(height: 20),

                  // Mission Statement
                  _buildMissionStatement(),
                  const SizedBox(height: 50),

                  // Enhanced loading indicator
                  _buildLoadingIndicator(),
                ],
              ),
            ),

            // Bottom version info
            _buildVersionInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundElements(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: [
          // Speech waveform background
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: Size(MediaQuery.of(context).size.width, 150),
              painter: _WaveformPainter(),
            ),
          ),

          // Floating speech bubbles
          Positioned(
            top: 100,
            right: 30,
            child: _buildSpeechBubble(Icons.chat_bubble_outline, 0.6),
          ),
          Positioned(
            top: 200,
            left: 20,
            child: _buildSpeechBubble(Icons.record_voice_over, 0.4),
          ),
          Positioned(
            bottom: 150,
            right: 50,
            child: _buildSpeechBubble(Icons.volume_up, 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeechBubble(IconData icon, double opacity) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildSpeechLogo() {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 20),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(-5, -5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Sound wave decoration
          Positioned.fill(
            child: CustomPaint(
              painter: _SoundWavePainter(),
            ),
          ),

          // Main icon
          Center(
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF2A52BE),
                    Color(0xFF1E90FF),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2A52BE).withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.record_voice_over_rounded,
                size: 35,
                color: Colors.white,
              ),
            ),
          ),

          // Activity indicator
          Positioned(
            top: 15,
            right: 15,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF38B000),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF38B000),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalTitle() {
    return Column(
      children: [
        // Main Title
        const Text(
          'Autism Speak',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 1.5,
            height: 1.1,
          ),
        ),

        // Subtitle with emphasis
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFFD166),
                Color(0xFFFF6B35),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'FLUENCY',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 3.0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMissionStatement() {
    return SizedBox(
      width: 280,
      child: Column(
        children: [
          // Main mission text
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: Colors.white,
              ),
              children: [
                TextSpan(
                  text: 'Transforming Communication\n',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                TextSpan(
                  text:
                      'Through Advanced Speech Assistance\nand Real-Time Fluency Support',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Feature highlights
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFeatureChip('Real-Time Feedback'),
              const SizedBox(width: 8),
              _buildFeatureChip('Personalized Exercises'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Column(
      children: [
        // Loading text
        const Text(
          'Initializing Speech Assistant',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),

        // Animated progress dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.8 - (index * 0.2)),
              ),
            );
          }),
        ),
        const SizedBox(height: 20),

        // Progress bar
        SizedBox(
          width: 150,
          height: 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVersionInfo() {
    return Positioned(
      bottom: 30,
      left: 0,
      right: 0,
      child: Column(
        children: [
          const Text(
            'Autism Speak Fluency v1.0',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Professional Speech Assistance Platform',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 10,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }
}

// Custom painter for sound wave background
class _SoundWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.shade100.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 3;

    // Draw concentric sound waves
    for (int i = 1; i <= 3; i++) {
      final radius = baseRadius + (i * 8);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for waveform at bottom
class _WaveformPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);

    // Create waveform pattern
    for (double i = 0; i < size.width; i += 20) {
      final height = size.height * (0.3 + 0.2 * (i / size.width));
      path.quadraticBezierTo(
        i + 10,
        size.height - height,
        i + 20,
        size.height,
      );
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
