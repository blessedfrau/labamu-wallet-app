import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:labamu_test/helper/app_theme.dart';
import 'package:labamu_test/presentation/screens/wallet_app.dart';


void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const WalletApp());
}

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wallet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const WalletScreen(),
    );
  }
}