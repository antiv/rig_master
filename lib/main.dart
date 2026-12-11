import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'screens/home_screen.dart';
import 'services/i18n_service.dart';
import 'services/store_partner_service.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await I18nService.instance.init();
  await StorePartnerService.instance.init();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  runApp(const RigMasterApp());
}

class RigMasterApp extends StatelessWidget {
  const RigMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RigMaster',
      debugShowCheckedModeBanner: false,
      theme: buildRigTheme(),
      home: const HomeScreen(),
    );
  }
}
