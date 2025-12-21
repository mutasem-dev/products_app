import 'package:flutter/material.dart';
import '../products_page.dart';
import '../database_provider.dart';
import 'package:provider/provider.dart';

import 'details_page.dart';
//import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  // if (Platform.isWindows || Platform.isLinux) {
  //   // Initialize FFI
  //   sqfliteFfiInit();
  // }

  // databaseFactory = databaseFactoryFfi;
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => DatabaseProvider.instance,
      builder: (context, child) => MaterialApp(
        debugShowCheckedModeBanner: false,
        routes: {
          '/': (context) => ProductsPage(),
          '/details': (context) => DetailsPage(),
        },
      ),
    );
  }
}
