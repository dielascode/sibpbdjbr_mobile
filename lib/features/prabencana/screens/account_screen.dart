import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/prabencana_auth_controller.dart';
import '../models/models.dart';
import '../prabencana_routes.dart';
import '../widgets/widgets.dart';

class PrabencanaAccountScreen extends StatefulWidget {
  const PrabencanaAccountScreen({super.key});

  @override
  State<PrabencanaAccountScreen> createState() =>
      _PrabencanaAccountScreenState();
}

class _PrabencanaAccountScreenState extends State<PrabencanaAccountScreen> {
  bool _pushEnabled = true;

  PrabencanaAuthController get _authController =>
      Get.find<PrabencanaAuthController>();

  @override
  void initState() {
    super.initState();
    if (_authController.currentUser.value == null) {
      _authController.loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final initials = _authController.initials;
    final name = _authController.displayName;
    final email = _authController.displayEmail;
    final role = _authController.displayRole;
    final phone = _authController.displayPhone;
    final isLoggingOut = _authController.isLoading.value;

    return PrabencanaPage(
      showBottomNav: true,
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 32, 16, 30),
          decoration: const BoxDecoration(
            color: prabencanaNavy,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
          ),
          child: Column(
            children: <Widget>[
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.10),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                role,
                style: const TextStyle(color: Colors.white70, fontSize: 10.5),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: PrabencanaCard(
            child: Column(
              children: <Widget>[
                PrabencanaInfoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Nama',
                  value: name,
                ),
                PrabencanaInfoRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: email,
                ),
                PrabencanaInfoRow(
                  icon: Icons.verified_user_outlined,
                  label: 'Role / jabatan',
                  value: role,
                ),
                if (phone != null && phone.trim().isNotEmpty)
                  PrabencanaInfoRow(
                    icon: Icons.phone_outlined,
                    label: 'Nomor telepon',
                    value: phone,
                  ),
              ],
            ),
          ),
        ),
        PrabencanaSection(
          title: 'Pengaturan',
          child: PrabencanaCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                SwitchListTile.adaptive(
                  value: _pushEnabled,
                  onChanged: (value) => setState(() => _pushEnabled = value),
                  activeColor: prabencanaOrange,
                  title: const Text(
                    'Notifikasi agenda',
                    style: TextStyle(
                      color: prabencanaInk,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 13),
                  dense: true,
                ),
                const Divider(height: 1, color: prabencanaLine),
                ListTile(
                  dense: true,
                  onTap: () =>
                      Get.toNamed<void>(PrabencanaRoutes.notifications),
                  title: const Text(
                    'Lihat notifikasi',
                    style: TextStyle(
                      color: prabencanaInk,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.notifications_none_rounded,
                    color: prabencanaMuted,
                    size: 18,
                  ),
                ),
                const Divider(height: 1, color: prabencanaLine),
                ListTile(
                  dense: true,
                  onTap: () => Get.toNamed<void>(PrabencanaRoutes.history),
                  title: const Text(
                    'Riwayat kegiatan',
                    style: TextStyle(
                      color: prabencanaInk,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.description_outlined,
                    color: prabencanaMuted,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 28),
          child: Column(
            children: <Widget>[
              PrabencanaButton(
                label: isLoggingOut ? 'Keluar...' : 'Keluar',
                icon: Icons.logout_rounded,
                outline: true,
                onPressed: isLoggingOut ? null : _authController.logout,
              ),
              const SizedBox(height: 9),
              const Text(
                'PRABENCANA v1.0',
                style: TextStyle(color: prabencanaMuted, fontSize: 9.5),
              ),
            ],
          ),
        ),
      ],
    );
  });
}
