import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../prabencana_routes.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';

class PrabencanaAccountScreen extends StatefulWidget {
  const PrabencanaAccountScreen({super.key});

  @override
  State<PrabencanaAccountScreen> createState() => _PrabencanaAccountScreenState();
}

class _PrabencanaAccountScreenState extends State<PrabencanaAccountScreen> {
  bool _pushEnabled = true;

  @override
  Widget build(BuildContext context) => PrabencanaPage(
        showBottomNav: true,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 30),
            decoration: const BoxDecoration(color: prabencanaNavy, borderRadius: BorderRadius.vertical(bottom: Radius.circular(22))),
            child: Column(children: <Widget>[
              Container(width: 78, height: 78, decoration: BoxDecoration(color: Colors.white.withOpacity(.10), shape: BoxShape.circle), child: const Center(child: Text('RW', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)))),
              const SizedBox(height: 12),
              const Text(PrabencanaStore.userName, style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              const Text(PrabencanaStore.userRole, style: TextStyle(color: Colors.white70, fontSize: 10.5)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: PrabencanaCard(child: Column(children: <Widget>[
              PrabencanaInfoRow(icon: Icons.person_outline_rounded, label: 'Nama', value: PrabencanaStore.userName),
              PrabencanaInfoRow(icon: Icons.mail_outline_rounded, label: 'Email', value: PrabencanaStore.userEmail),
              PrabencanaInfoRow(icon: Icons.verified_user_outlined, label: 'Role / jabatan', value: PrabencanaStore.userRole),
            ])),
          ),
          PrabencanaSection(
            title: 'Pengaturan',
            child: PrabencanaCard(padding: EdgeInsets.zero, child: Column(children: <Widget>[
              SwitchListTile.adaptive(
                value: _pushEnabled,
                onChanged: (value) => setState(() => _pushEnabled = value),
                activeColor: prabencanaOrange,
                title: const Text('Notifikasi agenda', style: TextStyle(color: prabencanaInk, fontSize: 11, fontWeight: FontWeight.w700)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 13),
                dense: true,
              ),
              const Divider(height: 1, color: prabencanaLine),
              ListTile(
                dense: true,
                onTap: () => Get.toNamed<void>(PrabencanaRoutes.notifications),
                title: const Text('Lihat notifikasi', style: TextStyle(color: prabencanaInk, fontSize: 11, fontWeight: FontWeight.w700)),
                trailing: const Icon(Icons.notifications_none_rounded, color: prabencanaMuted, size: 18),
              ),
              const Divider(height: 1, color: prabencanaLine),
              ListTile(
                dense: true,
                onTap: () => Get.toNamed<void>(PrabencanaRoutes.history),
                title: const Text('Riwayat kegiatan', style: TextStyle(color: prabencanaInk, fontSize: 11, fontWeight: FontWeight.w700)),
                trailing: const Icon(Icons.description_outlined, color: prabencanaMuted, size: 18),
              ),
            ])),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 28),
            child: Column(children: <Widget>[
              PrabencanaButton(label: 'Keluar', icon: Icons.logout_rounded, outline: true, onPressed: () => Get.offNamed<void>(PrabencanaRoutes.login)),
              const SizedBox(height: 9),
              const Text('PRABENCANA v0.1 prototype', style: TextStyle(color: prabencanaMuted, fontSize: 9.5)),
            ]),
          ),
        ],
      );
}
