import 'package:flutter/material.dart';

class ProfilDetailScreen extends StatelessWidget {
  const ProfilDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;

    final horizontalPadding = screenWidth < 360 ? 14.0 : 18.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),

                  const SizedBox(height: 12),

                  _buildProfileHeader(),

                  const SizedBox(height: 14),

                  const Text(
                    'Profil singkat',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF42546A),
                    ),
                  ),

                  const SizedBox(height: 7),

                  _buildDescriptionCard(),

                  const SizedBox(height: 14),

                  const Text(
                    'Tugas BPBD',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF42546A),
                    ),
                  ),

                  const SizedBox(height: 7),

                  _buildTaskCard(),

                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(9),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: const Color(0xFFE1E7EE),
                ),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: Color(0xFF526278),
              ),
            ),
          ),
        ),

        const SizedBox(width: 9),

        const Expanded(
          child: Text(
            'Profil BPBD',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF25344B),
            ),
          ),
        ),

        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: const Color(0xFFE1E7EE),
            ),
          ),
          child: const Icon(
            Icons.settings_outlined,
            size: 18,
            color: Color(0xFF526278),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF12385F),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              color: Color(0xFFFF7800),
              size: 22,
            ),
          ),

          const SizedBox(width: 10),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BPBD Kabupaten Jember',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Tangguh • Tanggap • Tuntas',
                  style: TextStyle(
                    color: Color(0xFFB9C8D9),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: const Color(0xFFE1E7EE),
        ),
      ),
      child: const Text(
        'Badan Penanggulangan Bencana Daerah (BPBD) '
            'adalah lembaga pemerintah non-departemen yang '
            'melaksanakan tugas penanggulangan bencana di '
            'daerah. BPBD Kabupaten Jember berperan dalam '
            'pencegahan, kesiapsiagaan, tanggap darurat, '
            'pemulihan, serta koordinasi penanganan bencana '
            'bersama seluruh pihak terkait.',
        style: TextStyle(
          fontSize: 10,
          height: 1.55,
          color: Color(0xFF718096),
        ),
      ),
    );
  }

  Widget _buildTaskCard() {
    final tasks = [
      'Mengkoordinasikan kegiatan mitigasi, kesiapsiagaan, tanggap darurat, dan pemulihan pasca bencana.',
      'Mengelola sumber daya, logistik, dan informasi bencana untuk mendukung penanggulangan bencana.',
      'Melakukan koordinasi dengan instansi terkait, masyarakat, dan relawan untuk mempercepat penanganan bencana.',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: const Color(0xFFE1E7EE),
        ),
      ),
      child: Column(
        children: List.generate(
          tasks.length,
              (index) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == tasks.length - 1 ? 0 : 11,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E8),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFF7800),
                      ),
                    ),
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: Text(
                      tasks[index],
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.45,
                        color: Color(0xFF718096),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}