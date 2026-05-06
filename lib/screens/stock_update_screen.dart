import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../models/stock_log.dart';
import '../providers/product_provider.dart';

class StockUpdateScreen extends StatefulWidget {
  @override
  _StockUpdateScreenState createState() => _StockUpdateScreenState();
}

class _StockUpdateScreenState extends State<StockUpdateScreen>
    with SingleTickerProviderStateMixin {
  String? selectedProductId;
  String type = 'in';
  final _quantityController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _animController.forward();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Color get _accentColor =>
      type == 'in' ? Colors.green.shade600 : Colors.deepOrange.shade600;

  Color get _accentColorLight =>
      type == 'in' ? Colors.green.shade50 : Colors.deepOrange.shade50;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);
    final selectedProduct = selectedProductId != null
        ? provider.getProductById(selectedProductId!)
        : null;

    int enteredQty = int.tryParse(_quantityController.text) ?? 0;
    int projectedQty = selectedProduct != null
        ? (type == 'in'
            ? selectedProduct.quantity + enteredQty
            : selectedProduct.quantity - enteredQty)
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Stock Update'),
        elevation: 0,
        backgroundColor: _accentColor,
        foregroundColor: Colors.white,
      ),
      body: provider.products.isEmpty
          ? _buildEmptyState()
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Operation Type Toggle ─────────────────────
                    _buildSectionLabel('Operation Type'),
                    SizedBox(height: 8),
                    _buildOperationToggle(),
                    SizedBox(height: 20),

                    // ── Product Selector ──────────────────────────
                    _buildSectionLabel('Select Product'),
                    SizedBox(height: 8),
                    _buildProductDropdown(provider),
                    SizedBox(height: 20),

                    // ── Current Stock Info ────────────────────────
                    if (selectedProduct != null) ...[
                      _buildCurrentStockCard(selectedProduct),
                      SizedBox(height: 20),
                    ],

                    // ── Quantity Input ────────────────────────────
                    _buildSectionLabel('Quantity'),
                    SizedBox(height: 8),
                    _buildQuantityInput(provider),
                    SizedBox(height: 20),

                    // ── Live Preview ──────────────────────────────
                    if (selectedProduct != null && enteredQty > 0) ...[
                      _buildPreviewCard(selectedProduct, enteredQty,
                          projectedQty),
                      SizedBox(height: 20),
                    ],

                    // ── Submit Button ─────────────────────────────
                    _buildSubmitButton(provider),
                    SizedBox(height: 32),

                    // ── Recent Activity ───────────────────────────
                    _buildRecentActivity(provider),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
          SizedBox(height: 16),
          Text(
            'No Products Available',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600]),
          ),
          SizedBox(height: 8),
          Text(
            'Add products first before updating stock',
            style: TextStyle(color: Colors.grey[500]),
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/addProduct'),
            icon: Icon(Icons.add),
            label: Text('Add Product'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.grey[700],
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildOperationToggle() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey[100],
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => type = 'in'),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: type == 'in' ? Colors.green.shade600 : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      color: type == 'in' ? Colors.white : Colors.grey[600],
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Stock In',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: type == 'in' ? Colors.white : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => type = 'out'),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: type == 'out'
                      ? Colors.deepOrange.shade600
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.remove_circle_outline,
                      color: type == 'out' ? Colors.white : Colors.grey[600],
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Stock Out',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: type == 'out' ? Colors.white : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductDropdown(ProductProvider provider) {
    return DropdownButtonFormField<String>(
      value: selectedProductId,
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.inventory, color: _accentColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        filled: true,
        fillColor: Colors.white,
      ),
      hint: Text('Choose a product'),
      items: provider.products.map((p) {
        Color dotColor = p.quantity == 0
            ? Colors.red
            : p.quantity <= p.minThreshold
                ? Colors.orange
                : Colors.green;
        return DropdownMenuItem(
          value: p.id,
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration:
                    BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              SizedBox(width: 10),
              Expanded(child: Text(p.name)),
              Text(
                'Qty: ${p.quantity}',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) => setState(() => selectedProductId = value),
      validator: (value) => value == null ? 'Please select a product' : null,
    );
  }

  Widget _buildCurrentStockCard(Product product) {
    Color statusColor = product.quantity == 0
        ? Colors.red
        : product.quantity <= product.minThreshold
            ? Colors.orange
            : Colors.green;
    String statusText = product.quantity == 0
        ? 'OUT OF STOCK'
        : product.quantity <= product.minThreshold
            ? 'LOW STOCK'
            : 'NORMAL';

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.inventory_2, color: statusColor, size: 24),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 4),
                Text(
                  'Category: ${product.category}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${product.quantity}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityInput(ProductProvider provider) {
    return Row(
      children: [
        // Decrement button
        Material(
          color: _accentColorLight,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              int current = int.tryParse(_quantityController.text) ?? 0;
              if (current > 1) {
                setState(() {
                  _quantityController.text = (current - 1).toString();
                });
              }
            },
            child: Container(
              width: 48,
              height: 48,
              child: Icon(Icons.remove, color: _accentColor),
            ),
          ),
        ),
        SizedBox(width: 12),
        // Quantity field
        Expanded(
          child: TextFormField(
            controller: _quantityController,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              hintText: '0',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: EdgeInsets.symmetric(vertical: 12),
              filled: true,
              fillColor: Colors.white,
            ),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Enter quantity';
              }
              int? q = int.tryParse(value);
              if (q == null || q <= 0) return 'Enter a valid positive number';
              if (type == 'out' && selectedProductId != null) {
                Product? p = provider.getProductById(selectedProductId!);
                if (p != null && q > p.quantity) {
                  return 'Cannot exceed available stock (${p.quantity})';
                }
              }
              return null;
            },
          ),
        ),
        SizedBox(width: 12),
        // Increment button
        Material(
          color: _accentColorLight,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              int current = int.tryParse(_quantityController.text) ?? 0;
              setState(() {
                _quantityController.text = (current + 1).toString();
              });
            },
            child: Container(
              width: 48,
              height: 48,
              child: Icon(Icons.add, color: _accentColor),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewCard(
      Product product, int enteredQty, int projectedQty) {
    bool isValid = projectedQty >= 0;
    Color resultColor = !isValid
        ? Colors.red
        : projectedQty == 0
            ? Colors.red
            : projectedQty <= product.minThreshold
                ? Colors.orange
                : Colors.green;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stock Preview',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Current stock
              Column(
                children: [
                  Text('Current',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                  SizedBox(height: 4),
                  Text(
                    '${product.quantity}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              SizedBox(width: 24),
              // Arrow
              Icon(
                type == 'in' ? Icons.arrow_forward : Icons.arrow_forward,
                color: _accentColor,
                size: 28,
              ),
              SizedBox(width: 8),
              // Operation
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _accentColorLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${type == 'in' ? '+' : '-'}$enteredQty',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _accentColor,
                    fontSize: 16,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward, color: _accentColor, size: 28),
              SizedBox(width: 24),
              // Projected stock
              Column(
                children: [
                  Text('After',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                  SizedBox(height: 4),
                  Text(
                    isValid ? '$projectedQty' : 'N/A',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: resultColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (!isValid) ...[
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Insufficient stock for this operation',
                    style: TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
          if (isValid && projectedQty <= product.minThreshold) ...[
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.orange, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      projectedQty == 0
                          ? 'Product will be out of stock!'
                          : 'Stock will fall below minimum threshold (${product.minThreshold})',
                      style: TextStyle(color: Colors.orange[800], fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubmitButton(ProductProvider provider) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: () => _submitStockUpdate(provider),
        icon: Icon(type == 'in' ? Icons.add_circle : Icons.remove_circle),
        label: Text(
          type == 'in' ? 'Add Stock' : 'Remove Stock',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _accentColor,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
        ),
      ),
    );
  }

  void _submitStockUpdate(ProductProvider provider) {
    if (!_formKey.currentState!.validate()) return;

    int quantity = int.parse(_quantityController.text.trim());

    StockLog log = StockLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      productId: selectedProductId!,
      type: type,
      quantity: quantity,
      date: DateTime.now(),
    );

    String result = provider.addStockLog(log);

    if (result == 'success') {
      Product? updatedProduct = provider.getProductById(selectedProductId!);

      // Show low stock warning if applicable
      if (updatedProduct != null &&
          updatedProduct.quantity <= updatedProduct.minThreshold) {
        _showLowStockAlert(updatedProduct);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text(
                type == 'in'
                    ? 'Added $quantity items successfully'
                    : 'Removed $quantity items successfully',
              ),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      // Reset form
      setState(() {
        _quantityController.clear();
        selectedProductId = null;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 8),
              Text(result),
            ],
          ),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _showLowStockAlert(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              product.quantity == 0 ? Icons.error : Icons.warning_amber_rounded,
              color: product.quantity == 0 ? Colors.red : Colors.orange,
              size: 28,
            ),
            SizedBox(width: 10),
            Text(
              product.quantity == 0 ? 'Out of Stock!' : 'Low Stock Alert!',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${product.name} stock is ${product.quantity == 0 ? "empty" : "running low"}.'),
            SizedBox(height: 8),
            Text(
              'Current: ${product.quantity} | Threshold: ${product.minThreshold}',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              'Consider restocking this item soon.',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Dismiss'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                type = 'in';
                selectedProductId = product.id;
                _quantityController.clear();
              });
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

  Widget _buildRecentActivity(ProductProvider provider) {
    final recentLogs = provider.getRecentLogs(limit: 5);
    if (recentLogs.isEmpty) return SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(),
        SizedBox(height: 8),
        Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 12),
        ...recentLogs.map((log) {
          Product? product = provider.getProductById(log.productId);
          bool isIn = log.type == 'in';
          return Container(
            margin: EdgeInsets.only(bottom: 8),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isIn
                        ? Colors.green.withOpacity(0.15)
                        : Colors.deepOrange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isIn ? Icons.add_circle : Icons.remove_circle,
                    color: isIn ? Colors.green : Colors.deepOrange,
                    size: 18,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product?.name ?? 'Unknown Product',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${isIn ? "Added" : "Removed"} ${log.quantity} items',
                        style:
                            TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatDate(log.date),
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }).toList(),
      ],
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
