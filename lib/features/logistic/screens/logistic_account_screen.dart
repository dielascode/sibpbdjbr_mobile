import 'package:flutter/material.dart';

import '../models/logistic_models.dart';
import '../services/logistic_store.dart';
import '../widgets/logistic_widgets.dart';
import 'logistic_login_screen.dart';

class LogisticAccountScreen extends StatelessWidget {
  final bool rootTab;
  const LogisticAccountScreen({super.key, this.rootTab = false});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: LogisticStore.instance,
    builder: (context, _) {
      final store = LogisticStore.instance;
      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: 'Akun Petugas',
          subtitle: 'Pengaturan akun dan notifikasi',
          showBack: !rootTab,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 24),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: logisticNavy,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.12),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: logisticOrange,
                      size: 33,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          store.officerName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Petugas Gudang Logistik',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          store.officerEmail,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 9.5,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: logisticOrange.withOpacity(.18),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Text(
                            'SEKSI LOGISTIK',
                            style: TextStyle(
                              color: logisticOrange,
                              fontSize: 8,
                              letterSpacing: .7,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Notifikasi & peringatan'),
            LogisticCard(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: store.notificationsForStock,
                    activeColor: logisticNavy,
                    title: const Text(
                      'Peringatan stok',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: logisticNavy,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    subtitle: const Text(
                      'Tampilkan notifikasi stok menipis dan stok kosong.',
                      style: TextStyle(
                        color: logisticMute,
                        fontSize: 9.5,
                        height: 1.35,
                      ),
                    ),
                    onChanged: (v) => store.updateAlertSettings(stock: v),
                  ),
                  const Divider(height: 1, color: logisticLine),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Ambang peringatan kedaluwarsa',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: logisticNavy,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Atur berapa hari sebelum tanggal kedaluwarsa sebuah batch mulai diperingatkan.',
                          style: TextStyle(
                            color: logisticMute,
                            fontSize: 9.5,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _ThresholdRow(
                          label: 'Kritis',
                          value: store.criticalDays,
                          min: 1,
                          max: 14,
                          color: logisticBad,
                          onChanged: (v) =>
                              store.updateAlertSettings(critical: v),
                        ),
                        _ThresholdRow(
                          label: 'Segera',
                          value: store.soonDays,
                          min: store.criticalDays,
                          max: 60,
                          color: logisticOrange,
                          onChanged: (v) => store.updateAlertSettings(
                            soon: v < store.criticalDays
                                ? store.criticalDays
                                : v,
                          ),
                        ),
                        _ThresholdRow(
                          label: 'Perlu dipantau',
                          value: store.watchDays,
                          min: store.soonDays,
                          max: 180,
                          color: logisticWarn,
                          onChanged: (v) => store.updateAlertSettings(
                            watch: v < store.soonDays ? store.soonDays : v,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Tentang aplikasi'),
            LogisticCard(
              padding: const EdgeInsets.all(0),
              child: Column(
                children: <Widget>[
                  const _AccountInfoRow(
                    icon: Icons.inventory_2_outlined,
                    title: 'Sistem Logistik BPBD Jember',
                    subtitle: 'Pencatatan barang masuk, barang keluar, stok, dan laporan.',
                  ),
                  const Divider(
                    height: 1,
                    indent: 13,
                    endIndent: 13,
                    color: logisticLine,
                  ),
                  const _AccountInfoRow(
                    icon: Icons.verified_user_outlined,
                    title: 'Hak akses',
                    subtitle: 'Petugas Gudang Logistik',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            LogisticPrimaryButton(
              label: 'Keluar dari akun',
              icon: Icons.logout_rounded,
              outline: true,
              onPressed: () async {
                final sure = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Keluar dari Logistik?'),
                    content: const Text('Kamu akan kembali ke halaman masuk.'),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Batal'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: logisticNavy,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Keluar'),
                      ),
                    ],
                  ),
                );
                if (sure == true && context.mounted)
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const LogisticLoginScreen(),
                    ),
                  );
              },
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'BPBD Kabupaten Jember',
                style: TextStyle(color: logisticMute, fontSize: 9.5),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _ThresholdRow extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final Color color;
  final ValueChanged<int> onChanged;
  const _ThresholdRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.color,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final safeMax = max < min ? min : max;
    final safeValue = value.clamp(min, safeMax);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: logisticMute,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withOpacity(.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '≤ $safeValue hari',
                  style: TextStyle(
                    fontSize: 10,
                    color: color,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: safeValue.toDouble(),
            min: min.toDouble(),
            max: safeMax.toDouble(),
            divisions: safeMax == min ? null : safeMax - min,
            activeColor: color,
            onChanged: (v) => onChanged(v.round()),
          ),
        ],
      ),
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _AccountInfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(13),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: logisticNavy50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: logisticNavy, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: logisticNavy,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 9.5,
                  height: 1.4,
                  color: logisticMute,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
