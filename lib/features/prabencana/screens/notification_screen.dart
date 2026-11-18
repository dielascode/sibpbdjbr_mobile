import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/models.dart';
import '../prabencana_routes.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';

class PrabencanaNotificationsScreen extends StatefulWidget {
  const PrabencanaNotificationsScreen({super.key});

  @override
  State<PrabencanaNotificationsScreen> createState() => _PrabencanaNotificationsScreenState();
}

class _PrabencanaNotificationsScreenState extends State<PrabencanaNotificationsScreen> {
  @override
  Widget build(BuildContext context) => PrabencanaPage(children: <Widget>[
        PrabencanaTopBar(
          title: 'Notifikasi',
          right: TextButton(
            onPressed: () => setState(() {
              for (final item in PrabencanaStore.notifications) {
                item.read = true;
              }
            }),
            child: const Text('Tandai dibaca', style: TextStyle(color: prabencanaOrange, fontSize: 10, fontWeight: FontWeight.w800)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(children: <Widget>[
            if (PrabencanaStore.notifications.isEmpty)
              const PrabencanaEmpty(text: 'Belum ada notifikasi')
            else
              ...PrabencanaStore.notifications.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PrabencanaCard(
                      onTap: () {
                        setState(() => item.read = true);
                        if (item.activityId != null) {
                          Get.toNamed<void>(PrabencanaRoutes.activity, arguments: <String, dynamic>{'id': item.activityId});
                        }
                      },
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                        Container(width: 40, height: 40, decoration: BoxDecoration(color: item.read ? prabencanaBg : const Color(0xFFFFF1DE), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.notifications_none_rounded, color: item.read ? prabencanaMuted : prabencanaOrange, size: 20)),
                        const SizedBox(width: 11),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                          Row(children: <Widget>[
                            Expanded(child: Text(item.category.toUpperCase(), style: const TextStyle(color: prabencanaMuted, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .5))),
                            Text(item.time, style: const TextStyle(color: Color(0xFFA0AEC0), fontSize: 9)),
                          ]),
                          const SizedBox(height: 3),
                          Text(item.title, style: const TextStyle(color: prabencanaInk, fontSize: 11.5, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Text(item.body, style: const TextStyle(color: prabencanaMuted, fontSize: 10, height: 1.4)),
                        ])),
                        if (!item.read) Container(width: 8, height: 8, margin: const EdgeInsets.only(left: 7, top: 4), decoration: const BoxDecoration(color: prabencanaOrange, shape: BoxShape.circle)),
                      ]),
                    ),
                  )),
            const SizedBox(height: 4),
            const Text('Notifikasi contoh untuk prototype; sumber data belum terhubung.', textAlign: TextAlign.center, style: TextStyle(color: prabencanaMuted, fontSize: 9)),
          ]),
        ),
      ]);
}
