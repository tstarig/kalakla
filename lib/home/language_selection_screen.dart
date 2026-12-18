import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import '../main.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  // 🌟 اسم الخط الموحّد للواجهة (كان "Cairo" وهو غير معرّف بـ pubspec.yaml)
  static const String _uiFont = 'KSARegularBold';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: const Color(0xFFDFDCD6).withValues(alpha: 0.85)),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF2E1A16), width: 2),
                        boxShadow: const [
                          BoxShadow(color: Color(0xFF2E1A16), offset: Offset(0, 4), blurRadius: 0)
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          "نُورُ\nالْهُدَى",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'ZakhrfaOutline',
                            height: 1.1,
                            color: Color(0xFF2E1A16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF2E1A16), width: 2),
                        boxShadow: const [
                          BoxShadow(color: Color(0xFF2E1A16), offset: Offset(0, 3), blurRadius: 0)
                        ],
                      ),
                      child: Text(
                        "اختر لغة التطبيق تفضلاً",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2E1A16),
                          fontFamily: _uiFont,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF2E1A16), width: 2),
                        boxShadow: const [
                          BoxShadow(color: Color(0xFF2E1A16), offset: Offset(0, 3), blurRadius: 0)
                        ],
                      ),
                      child: Text(
                        "Please choose your preferred language",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2E1A16),
                          fontFamily: _uiFont,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    _buildLanguageButton(context, "العربية (Arabic)", const Locale('ar', '')),
                    const SizedBox(height: 12),
                    _buildLanguageButton(context, "English", const Locale('en', '')),
                    const SizedBox(height: 12),
                    _buildLanguageButton(context, "Français (French)", const Locale('fr', '')),
                    const SizedBox(height: 12),
                    _buildLanguageButton(context, "हिन्दी (Hindi)", const Locale('hi', '')),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageButton(BuildContext context, String title, Locale locale) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF433431),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: Color(0xFF2E1A16), width: 2),
          ),
          elevation: 4,
        ),
        onPressed: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('selected_language', locale.languageCode);
          await prefs.setBool('is_first_launch', false);

          if (context.mounted) {
            NourAlHudaApp.setLocale(context, locale);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          }
        },
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: _uiFont,
          ),
        ),
      ),
    );
  }
}