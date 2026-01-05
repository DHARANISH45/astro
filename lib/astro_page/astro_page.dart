import 'package:flutter/material.dart';
import 'package:my_flutter_app/astro_page/welcome.dart';

class AstroPage extends StatelessWidget {
  const AstroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🌌 1️⃣ Full-screen galaxy background
          Positioned.fill(
            child: Image.asset(
              'assets/images/image.png', // your galaxy image
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),

          // 🌠 2️⃣ Smooth fade from deep blue to white (like your reference image)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromARGB(0, 0, 0, 0),          // top transparent
                  Color.fromARGB(180, 30, 30, 60),     // mid-night bluish glow
                  Color.fromARGB(255, 255, 255, 255),  // bottom white
                ],
                stops: [0.55, 0.8, 1.0],
              ),
            ),
          ),

          // ✨ 3️⃣ Center text slightly above the white glow
          Align(
            alignment: Alignment(0, 0.5),
            child: const Text(
              '"Discover\nyour destiny\nunder the stars"',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                height: 1.3,
                fontFamily: 'InterTight',
                shadows: [
                  Shadow(
                    blurRadius: 10,
                    color: Colors.black54,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
            ),
          ),

          // 🌟 4️⃣ “Get Started” button at bottom
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Welcome(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6A0DAD), Color(0xFFAB47BC)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: const Text(
                        'Get Started',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
