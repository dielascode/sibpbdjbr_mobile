import 'package:flutter/material.dart';

void main() {
  runApp(const SiBpbdApp());
}

class SiBpbdApp extends StatelessWidget {
  const SiBpbdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SI-BPBD',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF21543C),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mediaQuery = MediaQuery.of(context);

            final screenWidth = mediaQuery.size.width;
            final screenHeight = mediaQuery.size.height;

            final isTablet = constraints.maxWidth >= 600;

            final formWidth = isTablet
                ? 450.0
                : screenWidth * 0.88;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: screenHeight,
                ),
                child: Center(
                  child: SizedBox(
                    width: formWidth,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 20 : 16,
                        vertical: 30,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: isTablet ? 90 : 75,
                            height: isTablet ? 90 : 75,
                            decoration: BoxDecoration(
                              color: const Color(0xFF21543C),
                              borderRadius: BorderRadius.circular(
                                isTablet ? 24 : 20,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'SI',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTablet ? 32 : 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(
                            height: isTablet ? 24 : 20,
                          ),

                          // ==========================
                          // JUDUL
                          // ==========================

                          Text(
                            'SI-BPBD',
                            style: TextStyle(
                              fontSize: isTablet ? 28 : 24,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1F2937),
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            'Admin Pusdalops',
                            style: TextStyle(
                              fontSize: isTablet ? 16 : 14,
                              color: const Color(0xFF6B7280),
                            ),
                          ),

                          SizedBox(
                            height: isTablet ? 36 : 30,
                          ),

                          // ==========================
                          // EMAIL
                          // ==========================

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Email',
                              style: TextStyle(
                                fontSize: isTablet ? 15 : 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF374151),
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          TextField(
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'Masukkan email',
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5E7EB),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5E7EB),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF21543C),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(
                            height: isTablet ? 20 : 16,
                          ),

                          // ==========================
                          // PASSWORD
                          // ==========================

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Password',
                              style: TextStyle(
                                fontSize: isTablet ? 15 : 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF374151),
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          TextField(
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: 'Masukkan password',
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                              ),
                              suffixIcon: const Icon(
                                Icons.visibility_off_outlined,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5E7EB),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5E7EB),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF21543C),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(
                            height: isTablet ? 28 : 24,
                          ),

                          // ==========================
                          // LOGIN
                          // ==========================

                          SizedBox(
                            width: double.infinity,
                            height: isTablet ? 54 : 50,
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                const Color(0xFF21543C),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: isTablet ? 16 : 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(
                            height: isTablet ? 24 : 20,
                          ),

                          // ==========================
                          // FOOTER
                          // ==========================

                          Text(
                            'Sistem Informasi BPBD Kabupaten Jember',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isTablet ? 12 : 11,
                              color: const Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}