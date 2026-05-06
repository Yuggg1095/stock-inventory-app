import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/product.dart';
import 'models/product_adapter.dart';
import 'models/stock_log.dart';
import 'models/stock_log_adapter.dart';
import 'providers/product_provider.dart';
import 'screens/add_product_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/product_management_screen.dart';
import 'screens/search_filter_screen.dart';
import 'screens/stock_history_screen.dart';
import 'screens/stock_update_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(StockLogAdapter());
  await Hive.openBox<Product>('products');
  await Hive.openBox<StockLog>('logs');
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ProductProvider())],
      child: MaterialApp(
        title: 'Inventory Management App',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/',
        routes: {
          '/': (context) => DashboardScreen(),
          '/products': (context) => ProductManagementScreen(),
          '/addProduct': (context) => AddProductScreen(),
          '/stockUpdate': (context) => StockUpdateScreen(),
          '/history': (context) => StockHistoryScreen(),
          '/search': (context) => SearchFilterScreen(),
        },
      ),
    );
  }
}
