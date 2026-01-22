import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:movie_app/screens/home_screen.dart';

class onboardingScreen2 extends StatelessWidget {
  const onboardingScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash2.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: Colors.grey[900]);
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 800,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    const Color(0xFF1E50A0).withOpacity(0.6), // Blue-ish tint
                    const Color(0xFF1E50A0),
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
                  "Because\nMoviesDeserve\nMore Than Queues",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 33,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                    fontFamily: "SpaceGrotesk",
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 40),

                InkWell(
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HomeScreen(),
                      ),
                      (route) => false,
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

                // // Indicator line (optional, seen in design bottom)
                // Center(
                //   child: Container(
                //     width: 134,
                //     height: 5,
                //     decoration: BoxDecoration(
                //       color: Colors.white, // or black based on theme
                //       borderRadius: BorderRadius.circular(10),
                //     ),
                //   ),
                // ),
                // const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
