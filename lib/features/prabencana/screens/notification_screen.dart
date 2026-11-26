import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/prabencana_data_controller.dart';
import '../models/models.dart';
import '../prabencana_routes.dart';
import '../widgets/widgets.dart';

class PrabencanaNotificationsScreen extends StatefulWidget {
  const PrabencanaNotificationsScreen({super.key});

  @override
  State<PrabencanaNotificationsScreen> createState() =>
      _PrabencanaNotificationsScreenState();
}

class _PrabencanaNotificationsScreenState
    extends State<PrabencanaNotificationsScreen> {
  PrabencanaDataController get _dataController =>
      Get.find<PrabencanaDataController>();

  @override
  void initState() {
    super.initState();
    if (!_dataController.hasLoaded) {
      _dataController.loadAll();
    }
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final items = _dataController.notifications;

    return PrabencanaPage(
      children: <Widget>[
        PrabencanaTopBar(
          title: 'Notifikasi',
          right: TextButton(
            onPressed: _dataController.markAllNotificationsRead,
            child: const Text(
              'Tandai dibaca',
              style: TextStyle(
                color: prabencanaOrange,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            children: <Widget>[
              if (_dataController.isLoading.value && items.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: prabencanaOrange),
                  ),
                )
              else if (items.isEmpty)
                const PrabencanaEmpty(text: 'Belum ada notifikasi')
              else
                ...items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PrabencanaCard(
                      onTap: () {
                        _dataController.markNotificationRead(item.id);
                        if (item.activityId != null) {
                          Get.toNamed<void>(
                            PrabencanaRoutes.activity,
                            arguments: <String, dynamic>{'id': item.activityId},
                          );
                        }
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: item.read
                                  ? prabencanaBg
                                  : const Color(0xFFFFF1DE),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.notifications_none_rounded,
                              color: item.read
                                  ? prabencanaMuted
                                  : prabencanaOrange,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        item.category.toUpperCase(),
                                        style: const TextStyle(
                                          color: prabencanaMuted,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: .5,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      item.time,
                                      style: const TextStyle(
                                        color: Color(0xFFA0AEC0),
                                        fontSize: 9,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    color: prabencanaInk,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.body,
                                  style: const TextStyle(
                                    color: prabencanaMuted,
                                    fontSize: 10,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!item.read)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(left: 7, top: 4),
                              decoration: const BoxDecoration(
                                color: prabencanaOrange,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  });
}
