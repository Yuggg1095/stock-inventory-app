import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../models/stock_log.dart';
import '../providers/product_provider.dart';

class StockHistoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Stock History')),
      body: ListView.builder(
        itemCount: provider.logs.length,
        itemBuilder: (context, index) {
          StockLog log = provider.logs[index];
          Product? product;
          try {
            product = provider.products.firstWhere(
              (p) => p.id == log.productId,
            );
          } catch (_) {
            product = null;
          }
          return ListTile(
            title: Text(product?.name ?? 'Unknown'),
            subtitle: Text(
              '${log.type == 'in' ? 'Added' : 'Removed'} ${log.quantity} on ${log.date.toString()}',
            ),
          );
        },
      ),
    );
  }
}
