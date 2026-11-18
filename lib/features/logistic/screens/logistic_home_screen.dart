import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/logistic_stock_controller.dart';
import '../controllers/logistic_incoming_controller.dart';
import '../controllers/logistic_outgoing_controller.dart';
import '../models/logistic_models.dart';
import '../widgets/logistic_widgets.dart';
import 'logistic_account_screen.dart';
import 'logistic_dashboard_screen.dart';
import 'logistic_stock_screen.dart';
import 'logistic_transactions_screen.dart';

class LogisticHomeScreen extends StatefulWidget {
  const LogisticHomeScreen({super.key});

  @override
  State<LogisticHomeScreen> createState() => _LogisticHomeScreenState();
}

class _LogisticHomeScreenState extends State<LogisticHomeScreen> {
  int _index = 0;
  @override
  void initState() {
    super.initState();

    Get.put(LogisticStockController(), permanent: true);
    Get.put(LogisticIncomingController(), permanent: true);
    Get.put(LogisticOutgoingController(), permanent: true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: logisticBg,
    body: IndexedStack(
      index: _index,
      children: const <Widget>[
        LogisticDashboardScreen(),
        LogisticStockScreen(rootTab: true),
        LogisticTransactionsScreen(rootTab: true),
        LogisticAccountScreen(rootTab: true),
      ],
    ),
    bottomNavigationBar: LogisticBottomNav(
      index: _index,
      onTap: (value) => setState(() => _index = value),
    ),
  );
}
