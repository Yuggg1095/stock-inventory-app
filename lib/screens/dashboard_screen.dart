import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../models/stock_log.dart';
import '../providers/product_provider.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _alertDismissed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowAlerts();
    });
  }

  void _checkAndShowAlerts() {
    final provider = Provider.of<ProductProvider>(context, listen: false);
    final alertProducts = provider.getAlertProducts();
    if (alertProducts.isNotEmpty && !_alertDismissed) {
      _showLowStockDialog(alertProducts);
    }
  }

  void _showLowStockDialog(List<Product> alertProducts) {
    final critical = alertProducts.where((p) => p.quantity == 0).toList();
    final low = alertProducts.where((p) => p.quantity > 0).toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.notification_important, color: Colors.deepOrange, size: 28),
            SizedBox(width: 10),
            Text('Stock Alerts', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (critical.isNotEmpty) ...[
                _alertSection('Critical – Out of Stock', Colors.red, critical),
                SizedBox(height: 12),
              ],
              if (low.isNotEmpty)
                _alertSection('Warning – Low Stock', Colors.orange, low),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _alertDismissed = true);
              Navigator.pop(ctx);
            },
            child: Text('Dismiss'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/stockUpdate');
            },
            child: Text('Restock Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _alertSection(String title, Color color, List<Product> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Container(
            width: 10, height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 8),
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
        ]),
        SizedBox(height: 6),
        ...items.take(5).map((p) => Padding(
          padding: EdgeInsets.only(left: 18, bottom: 4),
          child: Text('• ${p.name} (Qty: ${p.quantity} / Min: ${p.minThreshold})', style: TextStyle(fontSize: 13)),
        )),
        if (items.length > 5)
          Padding(
            padding: EdgeInsets.only(left: 18),
            child: Text('...and ${items.length - 5} more', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);
    int totalProducts = provider.products.length;
    int lowStock = provider.getLowStockProducts().length;
    int outOfStock = provider.getCriticalStockProducts().length;
    int normalStock = provider.getNormalStockProducts().length;
    List<Product> recentlyUpdated = provider.getRecentlyUpdatedProducts(limit: 5);
    List<Product> alertProducts = provider.getAlertProducts();

    return Scaffold(
      appBar: AppBar(
        title: Text('Inventory Dashboard'),
        elevation: 0,
        backgroundColor: Colors.indigo.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () => Navigator.pushNamed(context, '/search'),
            tooltip: 'Search & Filter',
          ),
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () => Navigator.pushNamed(context, '/history'),
            tooltip: 'Stock History',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Stats Header ──────────────────────────────────
            Container(
              width: double.infinity,
              color: Colors.indigo.shade600,
              padding: EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Overview', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      _statCard('Total', totalProducts, Icons.inventory_2, Colors.white),
                      SizedBox(width: 8),
                      _statCard('Normal', normalStock, Icons.check_circle, Colors.greenAccent),
                      SizedBox(width: 8),
                      _statCard('Low', lowStock, Icons.warning_amber_rounded, Colors.orangeAccent),
                      SizedBox(width: 8),
                      _statCard('Critical', outOfStock, Icons.error, Colors.redAccent),
                    ],
                  ),
                ],
              ),
            ),

            // ── Alert Banner ──────────────────────────────────
            if (alertProducts.isNotEmpty && !_alertDismissed)
              Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.notification_important, color: Colors.deepOrange, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Stock Alert', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.deepOrange.shade800)),
                          SizedBox(height: 2),
                          Text('${alertProducts.length} items need attention', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _alertDismissed = true),
                      icon: Icon(Icons.close, size: 18, color: Colors.grey),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Quick Actions ───────────────────────────
                  Text('Quick Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      _actionButton(context, Icons.shopping_bag_outlined, 'Products', Colors.indigo, '/products'),
                      SizedBox(width: 10),
                      _actionButton(context, Icons.add_circle_outline, 'Add New', Colors.green, '/addProduct'),
                      SizedBox(width: 10),
                      _actionButton(context, Icons.sync_alt, 'Update Stock', Colors.blue, '/stockUpdate'),
                      SizedBox(width: 10),
                      _actionButton(context, Icons.assessment_outlined, 'History', Colors.purple, '/history'),
                    ],
                  ),
                  SizedBox(height: 24),

                  // ── Low Stock Items ─────────────────────────
                  if (alertProducts.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                        SizedBox(width: 8),
                        Text('Low Stock Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Spacer(),
                        Text('${alertProducts.length} items', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    SizedBox(height: 12),
                    ...alertProducts.map((p) {
                      bool isCritical = p.quantity == 0;
                      Color sc = isCritical ? Colors.red : Colors.orange;
                      String sl = isCritical ? 'CRITICAL' : 'LOW';
                      double pct = p.minThreshold > 0 ? (p.quantity / (p.minThreshold * 2)).clamp(0.0, 1.0) : 0;
                      return Card(
                        margin: EdgeInsets.only(bottom: 10),
                        elevation: 1,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(isCritical ? Icons.error : Icons.warning_amber_rounded, color: sc, size: 28),
                              SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: [
                                      Expanded(child: Text(p.name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(color: sc.shade50, borderRadius: BorderRadius.circular(8)),
                                        child: Text(sl, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: sc)),
                                      ),
                                    ]),
                                    SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: pct,
                                        backgroundColor: Colors.grey.shade200,
                                        valueColor: AlwaysStoppedAnimation<Color>(sc),
                                        minHeight: 6,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Text('Qty: ${p.quantity} / Min: ${p.minThreshold} • ${p.category}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                    SizedBox(height: 24),
                  ],

                  // ── Recently Updated ────────────────────────
                  if (recentlyUpdated.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(Icons.update, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Text('Recently Updated', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 12),
                    ...recentlyUpdated.map((p) {
                      StockLog? lastLog = provider.getLastLogForProduct(p.id);
                      Color sc = p.quantity == 0 ? Colors.red : p.quantity <= p.minThreshold ? Colors.orange : Colors.green;
                      String st = p.quantity == 0 ? 'Out of Stock' : p.quantity <= p.minThreshold ? 'Low Stock' : 'Normal';
                      return Card(
                        margin: EdgeInsets.only(bottom: 8),
                        elevation: 0,
                        color: Colors.grey[50],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          leading: Icon(
                            lastLog?.type == 'in' ? Icons.arrow_downward : Icons.arrow_upward,
                            color: sc,
                            size: 24,
                          ),
                          title: Text(p.name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          subtitle: Text(
                            lastLog != null
                                ? '${lastLog.type == 'in' ? 'Added' : 'Removed'} ${lastLog.quantity} • ${_formatDate(lastLog.date)}'
                                : 'No activity',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${p.quantity}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: sc)),
                              Text(st, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: sc)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                    SizedBox(height: 24),
                  ],

                  // ── Empty state ─────────────────────────────
                  if (totalProducts == 0)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Column(children: [
                          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
                          SizedBox(height: 16),
                          Text('No Products Yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[600])),
                          SizedBox(height: 8),
                          Text('Start by adding products to your inventory', style: TextStyle(color: Colors.grey[500])),
                          SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, '/addProduct'),
                            icon: Icon(Icons.add),
                            label: Text('Add First Product'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                          ),
                        ]),
                      ),
                    )
                  else if (alertProducts.isEmpty && recentlyUpdated.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Column(children: [
                          Icon(Icons.check_circle, size: 64, color: Colors.green[200]),
                          SizedBox(height: 16),
                          Text('All Products in Stock!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.green[600])),
                        ]),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Stat card (simple, no withOpacity) ───────────────────
  Widget _statCard(String label, int value, IconData icon, Color iconColor) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Color.fromRGBO(255, 255, 255, 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          Icon(icon, color: iconColor, size: 22),
          SizedBox(height: 8),
          Text('$value', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
      ),
    );
  }

  // ── Action button (using ElevatedButton for reliable web taps) ──
  Widget _actionButton(BuildContext context, IconData icon, String label, Color color, String route) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () => Navigator.pushNamed(context, route),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.shade50,
          foregroundColor: color,
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: color.shade100),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 26),
            SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}

// Helper extension to get shade50/shade100 from any Color
extension on Color {
  Color get shade50 => Color.fromRGBO(red, green, blue, 0.08);
  Color get shade100 => Color.fromRGBO(red, green, blue, 0.2);
}
