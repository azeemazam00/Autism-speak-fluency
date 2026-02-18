import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<StreakData> _streakDataFuture;
  late Future<double> _weeklyProgressFuture;

  @override
  void initState() {
    super.initState();
    _streakDataFuture = _loadStreakData();
    _weeklyProgressFuture = _calculateWeeklyProgress();
  }

  Future<StreakData> _loadStreakData() async {
    final prefs = await SharedPreferences.getInstance();
    final lastLoginDateStr = prefs.getString('last_login_date');
    final currentStreak = prefs.getInt('current_streak') ?? 0;
    final lastStreak = prefs.getInt('longest_streak') ?? 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (lastLoginDateStr != null) {
      final lastLoginDate = DateTime.parse(lastLoginDateStr);
      final yesterday = DateTime(now.year, now.month, now.day - 1);

      if (lastLoginDate.isBefore(yesterday)) {
        // Streak broken
        await prefs.setInt('current_streak', 1);
        await prefs.setString('last_login_date', today.toIso8601String());
        return StreakData(currentStreak: 1, longestStreak: lastStreak);
      } else if (lastLoginDate.isBefore(today)) {
        // Continue streak
        final newStreak = currentStreak + 1;
        final newLongestStreak =
            newStreak > lastStreak ? newStreak : lastStreak;

        await prefs.setInt('current_streak', newStreak);
        await prefs.setInt('longest_streak', newLongestStreak);
        await prefs.setString('last_login_date', today.toIso8601String());

        return StreakData(
          currentStreak: newStreak,
          longestStreak: newLongestStreak,
        );
      } else {
        // Already logged in today
        return StreakData(
          currentStreak: currentStreak,
          longestStreak: lastStreak,
        );
      }
    } else {
      // First time login
      await prefs.setInt('current_streak', 1);
      await prefs.setInt('longest_streak', 1);
      await prefs.setString('last_login_date', today.toIso8601String());

      return StreakData(currentStreak: 1, longestStreak: 1);
    }
  }

  Future<double> _calculateWeeklyProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    // Get practice sessions this week
    final sessions = prefs.getStringList('practice_sessions') ?? [];
    int weeklySessions = 0;

    for (final session in sessions) {
      final sessionDate = DateTime.parse(session);
      if (sessionDate.isAfter(startOfWeek.subtract(const Duration(days: 1)))) {
        weeklySessions++;
      }
    }

    // Remove old sessions (older than 30 days)
    final recentSessions = sessions.where((session) {
      final sessionDate = DateTime.parse(session);
      return sessionDate.isAfter(now.subtract(const Duration(days: 30)));
    }).toList();

    await prefs.setStringList('practice_sessions', recentSessions);

    // Calculate progress percentage (max 7 sessions per week = 100%)
    final progress = (weeklySessions / 7).clamp(0.0, 1.0);

    // Record today's session if not already recorded
    final today = DateFormat('yyyy-MM-dd').format(now);
    if (!recentSessions.any((session) => session.startsWith(today))) {
      recentSessions.add(now.toIso8601String());
      await prefs.setStringList('practice_sessions', recentSessions);
    }

    return progress;
  }

  void _recordPracticeSession() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);

    // Get current sessions
    final sessions = prefs.getStringList('practice_sessions') ?? [];

    // Check if we already recorded a session today
    if (!sessions.any((session) => session.startsWith(today))) {
      sessions.add(now.toIso8601String());
      await prefs.setStringList('practice_sessions', sessions);

      // Recalculate progress
      setState(() {
        _weeklyProgressFuture = _calculateWeeklyProgress();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 768;
    final isDesktop = screenSize.width > 1024;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              backgroundColor: const Color(0xFF2563EB),
              elevation: 0,
              floating: true,
              snap: true,
              centerTitle: false,
              automaticallyImplyLeading: false,
              title: const _AppTitle(),
              actions: const [_UserProfileMenu()],
              titleSpacing: 16,
              toolbarHeight: 64,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF2563EB),
                      const Color(0xFF1D4ED8),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop
                    ? 48
                    : isTablet
                        ? 32
                        : 24,
                vertical: 24,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _WelcomeSection(displayName: _getUserName()),
                  const SizedBox(height: 32),
                  const _DailyInsightCard(),
                  const SizedBox(height: 32),
                  _ProgressDashboard(
                    streakDataFuture: _streakDataFuture,
                    weeklyProgressFuture: _weeklyProgressFuture,
                  ),
                  const SizedBox(height: 40),
                  _buildActionButtons(context),
                  const SizedBox(height: 32),
                  const _MotivationSection(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getUserName() {
    final user = FirebaseAuth.instance.currentUser;
    return user?.displayName ?? user?.email?.split('@').first ?? 'User';
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Sentence Completion Helper Button
        _GradientActionButton(
          onPressed: () {
            _recordPracticeSession();
            Navigator.pushNamed(context, '/realtime-speech');
          },
          gradient: const LinearGradient(
            colors: [Color(0xFF10B981), Color(0xFF059669)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          icon: Icons.auto_awesome_rounded,
          text: "Sentence Completion Helper",
        ),

        const SizedBox(height: 16),

        // Recording Session Button
        _GradientActionButton(
          onPressed: () {
            _recordPracticeSession();
            Navigator.pushNamed(context, '/recording');
          },
          gradient: const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          icon: Icons.mic_rounded,
          text: "Start Recording Session",
        ),
      ],
    );
  }
}

class StreakData {
  final int currentStreak;
  final int longestStreak;

  StreakData({required this.currentStreak, required this.longestStreak});
}

// Gradient Action Button Component
class _GradientActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Gradient gradient;
  final IconData icon;
  final String text;

  const _GradientActionButton({
    required this.onPressed,
    required this.gradient,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_forward_rounded,
                      color: Colors.white, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppTitle extends StatelessWidget {
  const _AppTitle();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 200),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.3),
                  Colors.white.withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.record_voice_over_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          const Flexible(
            child: Text(
              "Autism Speak",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _UserProfileMenu extends StatelessWidget {
  const _UserProfileMenu();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.2),
                Colors.white.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child:
              const Icon(Icons.person_rounded, size: 20, color: Colors.white),
        ),
        onSelected: (value) {
          if (value == 'profile') {
            Navigator.pushNamed(context, '/profile');
          } else if (value == 'edit-profile') {
            // Navigate to edit profile screen
            Navigator.pushNamed(context, '/edit-profile');
          } else if (value == 'logout') {
            _showLogoutDialog(context);
          }
        },
        itemBuilder: (BuildContext context) => [
          PopupMenuItem(
            value: 'profile',
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_outline,
                      size: 18, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                const Text('View Profile'),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'edit-profile',
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit_outlined,
                      size: 18, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                const Text('Edit Profile'),
              ],
            ),
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            value: 'logout',
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.logout, size: 18, color: Colors.red),
                ),
                const SizedBox(width: 12),
                const Text('Logout', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.logout, color: Colors.red.shade600, size: 32),
              ),
              const SizedBox(height: 16),
              const Text(
                "Sign Out",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Are you sure you want to sign out?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("Cancel"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _performLogout(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("Sign Out"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _performLogout(BuildContext context) async {
    try {
      Navigator.pop(context);
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 8),
                Expanded(child: Text('Sign out failed: $e')),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }
}

class _WelcomeSection extends StatelessWidget {
  final String displayName;

  const _WelcomeSection({required this.displayName});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Welcome back, ",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(Icons.waving_hand_rounded,
                color: Colors.amber.shade600, size: 18),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          displayName,
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
            height: 1.1,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.shade100),
          ),
          child: Text(
            "Ready to continue your speech fluency journey?",
            style: TextStyle(
              fontSize: 14,
              color: Colors.blue.shade800,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _DailyInsightCard extends StatelessWidget {
  const _DailyInsightCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withOpacity(0.4),
            blurRadius: 25,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.psychology_outlined,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "DAILY INSIGHT",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withOpacity(0.9),
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Practice in a calm environment for optimal clarity and confidence building",
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressDashboard extends StatelessWidget {
  final Future<StreakData> streakDataFuture;
  final Future<double> weeklyProgressFuture;

  const _ProgressDashboard({
    required this.streakDataFuture,
    required this.weeklyProgressFuture,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 768;
    final cardWidth = isTablet ? (screenWidth - 100) / 2 : screenWidth - 48;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              "Progress Overview",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "This Week",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        FutureBuilder(
          future: Future.wait([streakDataFuture, weeklyProgressFuture]),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Column(
                children: [
                  _ProgressCard(
                    width: cardWidth,
                    icon: Icons.local_fire_department_rounded,
                    title: "Current Streak",
                    value: "Loading...",
                    subtitle: "Calculating your streak",
                    color: const Color(0xFFF59E0B),
                    progress: 0.7,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ProgressCard(
                    width: cardWidth,
                    icon: Icons.trending_up_rounded,
                    title: "Weekly Progress",
                    value: "Loading...",
                    subtitle: "Calculating progress",
                    color: const Color(0xFF10B981),
                    progress: 0.65,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                    ),
                  ),
                ],
              );
            }

            if (snapshot.hasError) {
              return Column(
                children: [
                  _ProgressCard(
                    width: cardWidth,
                    icon: Icons.error_outline_rounded,
                    title: "Current Streak",
                    value: "Error",
                    subtitle: "Unable to load data",
                    color: Colors.red,
                    progress: 0.0,
                    gradient: const LinearGradient(
                      colors: [Colors.red, Colors.redAccent],
                    ),
                  ),
                ],
              );
            }

            final streakData = snapshot.data![0] as StreakData;
            final weeklyProgress = snapshot.data![1] as double;

            final streakText =
                "${streakData.currentStreak} ${streakData.currentStreak == 1 ? 'day' : 'days'}";
            final streakSubtitle = streakData.currentStreak > 1
                ? "Keep it up! Longest: ${streakData.longestStreak} days"
                : "Start your streak today!";

            final progressPercentage = (weeklyProgress * 100).round();
            final progressText = "$progressPercentage%";
            final progressSubtitle = weeklyProgress >= 0.8
                ? "Excellent progress!"
                : weeklyProgress >= 0.5
                    ? "On track to goal"
                    : "Keep practicing!";

            return Column(
              children: [
                _ProgressCard(
                  width: cardWidth,
                  icon: Icons.local_fire_department_rounded,
                  title: "Current Streak",
                  value: streakText,
                  subtitle: streakSubtitle,
                  color: const Color(0xFFF59E0B),
                  progress: (streakData.currentStreak / 30).clamp(0.0, 1.0),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                  ),
                ),
                const SizedBox(height: 16),
                _ProgressCard(
                  width: cardWidth,
                  icon: Icons.trending_up_rounded,
                  title: "Weekly Progress",
                  value: progressText,
                  subtitle: progressSubtitle,
                  color: const Color(0xFF10B981),
                  progress: weeklyProgress,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final double width;
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final double progress;
  final Gradient gradient;

  const _ProgressCard({
    required this.width,
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.progress,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: color,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey.shade200,
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                  minHeight: 8,
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MotivationSection extends StatelessWidget {
  const _MotivationSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF0F9FF), Color(0xFFE0F2FE)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade100.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.auto_awesome_rounded,
                color: Colors.amber.shade700, size: 36),
          ),
          const SizedBox(height: 16),
          const Text(
            "Consistent practice brings you closer to your goals. Every small step counts!",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "Keep making progress! 🎯",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.amber.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
