import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

// Import your screens
import 'screens/edit_profile_screen.dart';
import 'screens/articulation_exercises_screen.dart';
import 'screens/ai_realtime_feedback.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/exercise_list_screen.dart';
import 'screens/recording_screen.dart';
import 'screens/feedback_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/realtime_speech_screen.dart';

// ✅ Dialogflow integration
import 'screens/dialogflow_screen.dart';
import 'services/dialogflow_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Simple Firebase initialization without options
  try {
    await Firebase.initializeApp();
    debugPrint('✅ Firebase initialized successfully');
  } catch (e) {
    debugPrint('⚠️ Firebase initialization: $e');
  }

  runApp(const AutismSpeakFluencyApp());
}

class AutismSpeakFluencyApp extends StatelessWidget {
  const AutismSpeakFluencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Autism Speak Fluency",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF434a54)),
          titleTextStyle: TextStyle(
            color: Color(0xFF434a54),
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
          centerTitle: true,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Color(0xFF2A52BE),
          unselectedItemColor: Color(0xFF9E9E9E),
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/main': (context) => const MainNavigation(),
        '/home': (context) => const HomeScreen(),
        '/exercises': (context) => const ExerciseListScreen(),
        '/articulation': (context) => const ArticulationExercisesScreen(),
        '/recording': (context) => const RecordingScreen(),
        '/feedback': (context) => const FeedbackScreen(),
        '/ai-feedback': (context) => const SentenceCompletionScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/realtime-speech': (context) => const RealTimeSpeechScreen(),
        '/dialogflow': (context) => const DialogflowScreen(),
        '/edit-profile': (context) => const EditProfileScreen(),

      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const RecordingScreen(), // Swapped with ExerciseListScreen
    const ExerciseListScreen(), // Swapped with RecordingScreen
    const FeedbackScreen(),
    const ProfileScreen(),
  ];

  final List<String> _screenTitles = const [
    "Home",
    "Practice", // Changed from "Exercises"
    "Exercises", // Changed from "Practice"
    "Feedback",
    "Profile"
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _navigateToRealTimeSpeech(BuildContext context) {
    Navigator.pushNamed(context, '/realtime-speech');
  }

  void _navigateToRealTimeAssistance(BuildContext context) {
    Navigator.pushNamed(context, '/ai-feedback');
  }

  void _navigateToAIFeedback(BuildContext context) {
    Navigator.pushNamed(context, '/ai-feedback');
  }

  void _navigateToDialogflow(BuildContext context) {
    Navigator.pushNamed(context, '/dialogflow');
  }

  void _navigateToArticulation(BuildContext context) {
    Navigator.pushNamed(context, '/articulation');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _screenTitles[_selectedIndex],
          style: const TextStyle(
            color: Color(0xFF434a54),
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: _selectedIndex == 1 // Changed from 2 to 1 (Practice tab)
            ? [
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A52BE).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.more_vert_rounded,
                        color: Color(0xFF2A52BE), size: 20),
                  ),
                  onPressed: () {
                    _showPracticeOptions(context);
                  },
                ),
              ]
            : null,
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton:
          _selectedIndex == 1 ? _buildPracticeFAB(context) : null,
    );
  }

  void _showPracticeOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top decoration
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 4),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Practice Options',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded,
                            size: 18, color: Colors.grey),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildPracticeOptionCard(
                      icon: Icons.face_retouching_natural_rounded,
                      title: 'Articulation Exercises',
                      subtitle: 'Lip, tongue, and sound exercises',
                      color: const Color(0xFF8B5CF6),
                      onTap: () {
                        Navigator.pop(context);
                        _navigateToArticulation(context);
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPracticeOptionCard(
                      icon: Icons.record_voice_over_rounded,
                      title: 'Real-Time Speech',
                      subtitle: 'Practice with speech recognition',
                      color: const Color(0xFF10B981),
                      onTap: () {
                        Navigator.pop(context);
                        _navigateToRealTimeSpeech(context);
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPracticeOptionCard(
                      icon: Icons.assist_walker_rounded,
                      title: 'Speech Assistant',
                      subtitle: 'Get help when you get stuck',
                      color: const Color(0xFFF59E0B),
                      onTap: () {
                        Navigator.pop(context);
                        _navigateToAIFeedback(context);
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPracticeOptionCard(
                      icon: Icons.auto_fix_high_rounded,
                      title: 'AI Sentence Completion',
                      subtitle: 'Get AI suggestions for your sentences',
                      color: const Color(0xFFEF4444),
                      onTap: () {
                        Navigator.pop(context);
                        _navigateToAIFeedback(context);
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPracticeOptionCard(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'Dialogflow Chat',
                      subtitle: 'Chat with Dialogflow AI',
                      color: const Color(0xFF3B82F6),
                      onTap: () {
                        Navigator.pop(context);
                        _navigateToDialogflow(context);
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      side: BorderSide(
                        color: const Color(0xFF2A52BE).withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2A52BE),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPracticeOptionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.1),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: color,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: const Color(0xFF2563EB),
          unselectedItemColor: const Color(0xFF64748B),
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          showUnselectedLabels: true,
          items: [
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _selectedIndex == 0
                      ? const Color(0xFF2563EB).withOpacity(0.1)
                      : Colors.transparent,
                ),
                child: Icon(
                  _selectedIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
                  size: _selectedIndex == 0 ? 24 : 22,
                ),
              ),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _selectedIndex == 1
                      ? const Color(0xFF2563EB).withOpacity(0.1)
                      : Colors.transparent,
                ),
                child: Icon(
                  _selectedIndex == 1 ? Icons.mic_rounded : Icons.mic_outlined,
                  size: _selectedIndex == 1 ? 24 : 22,
                ),
              ),
              label: "Practice", // Changed from "Exercises"
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _selectedIndex == 2
                      ? const Color(0xFF2563EB).withOpacity(0.1)
                      : Colors.transparent,
                ),
                child: Icon(
                  _selectedIndex == 2
                      ? Icons.fitness_center_rounded
                      : Icons.fitness_center_outlined,
                  size: _selectedIndex == 2 ? 24 : 22,
                ),
              ),
              label: "Exercises", // Changed from "Practice"
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _selectedIndex == 3
                      ? const Color(0xFF2563EB).withOpacity(0.1)
                      : Colors.transparent,
                ),
                child: Icon(
                  _selectedIndex == 3
                      ? Icons.analytics_rounded
                      : Icons.analytics_outlined,
                  size: _selectedIndex == 3 ? 24 : 22,
                ),
              ),
              label: "Feedback",
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _selectedIndex == 4
                      ? const Color(0xFF2563EB).withOpacity(0.1)
                      : Colors.transparent,
                ),
                child: Icon(
                  _selectedIndex == 4
                      ? Icons.person_rounded
                      : Icons.person_outlined,
                  size: _selectedIndex == 4 ? 24 : 22,
                ),
              ),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPracticeFAB(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        _showPracticeOptions(context);
      },
      backgroundColor: const Color(0xFF2563EB),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 4,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2563EB).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, size: 24),
      ),
    );
  }
}