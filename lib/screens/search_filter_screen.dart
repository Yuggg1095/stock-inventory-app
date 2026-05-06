import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import 'add_product_screen.dart';

class SearchFilterScreen extends StatefulWidget {
  @override
  _SearchFilterScreenState createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  String query = '';
  String category = '';
  String status = '';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);
    List<Product> filtered = provider.searchProducts(query, category, status);
    return Scaffold(
      appBar: AppBar(title: Text('Search & Filter')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(labelText: 'Search by name'),
              onChanged: (value) => setState(() => query = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButtonFormField<String>(
              value: category.isEmpty ? null : category,
              decoration: InputDecoration(labelText: 'Category'),
              items: provider.getCategories().map((c) {
                return DropdownMenuItem(value: c, child: Text(c));
              }).toList(),
              onChanged: (value) => setState(() => category = value ?? ''),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButtonFormField<String>(
              value: status.isEmpty ? null : status,
              decoration: InputDecoration(labelText: 'Status'),
              items: ['Available', 'Low', 'Out of stock'].map((s) {
                return DropdownMenuItem(value: s, child: Text(s));
              }).toList(),
              onChanged: (value) => setState(() => status = value ?? ''),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                Product p = filtered[index];
                Color color;
                if (p.quantity == 0)
                  color = Colors.red;
                else if (p.quantity <= p.minThreshold)
                  color = Colors.yellow;
                else
                  color = Colors.green;
                return Card(
                  color: color,
                  child: ListTile(
                    title: Text(p.name),
                    subtitle: Text(
                      'Category: ${p.category}\nQuantity: ${p.quantity}',
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddProductScreen(product: p),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
