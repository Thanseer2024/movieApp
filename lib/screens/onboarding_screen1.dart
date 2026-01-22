import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:movie_app/screens/onboarding_screen2.dart';

class onboardingScreen1 extends StatelessWidget {
  const onboardingScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash1.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: Colors.grey[850]);
              },
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 500,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    const Color(0xFF9C9F8E).withOpacity(0.6),
                    const Color(0xFF9C9F8E),
                  ],
                  stops: const [0.0, 0.4, 0.8],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Catch Every\nBlockbuster Without\nthe Queue",
                  style: TextStyle(
                    color: Color(0xFF2F302E),
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    fontFamily: 'SpaceGrotesk',
                  ),
                ),
                const SizedBox(height: 40),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const onboardingScreen2(),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC4C4C4).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(80),
                      border: Border.all(color: Colors.white30),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      "NEXT",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        fontFamily: "SpaceGrotesk",
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
