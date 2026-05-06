import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product;
  AddProductScreen({this.product});

  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _quantityController;
  late TextEditingController _minThresholdController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _categoryController =
        TextEditingController(text: widget.product?.category ?? '');
    _quantityController =
        TextEditingController(text: widget.product?.quantity.toString() ?? '0');
    _minThresholdController = TextEditingController(
        text: widget.product?.minThreshold.toString() ?? '0');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _quantityController.dispose();
    _minThresholdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context, listen: false);
    bool isEdit = widget.product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Product' : 'Add New Product'),
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name Field
                  Text(
                    'Product Name',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'Enter product name',
                      prefixIcon: Icon(Icons.shopping_bag),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Product name cannot be empty';
                      }
                      if (value.length < 2) {
                        return 'Product name must be at least 2 characters';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),

                  // Category Field
                  Text(
                    'Category',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _categoryController,
                    decoration: InputDecoration(
                      hintText: 'e.g., Electronics, Clothing, Food',
                      prefixIcon: Icon(Icons.category),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Category cannot be empty';
                      }
                      if (value.length < 2) {
                        return 'Category must be at least 2 characters';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),

                  // Quantity Field
                  Text(
                    'Quantity Available',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _quantityController,
                    decoration: InputDecoration(
                      hintText: '0',
                      prefixIcon: Icon(Icons.add_circle),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Quantity cannot be empty';
                      }
                      int? q = int.tryParse(value);
                      if (q == null) {
                        return 'Please enter a valid number';
                      }
                      if (q < 0) {
                        return 'Quantity cannot be negative';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),

                  // Minimum Threshold Field
                  Text(
                    'Minimum Threshold Level',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _minThresholdController,
                    decoration: InputDecoration(
                      hintText: '0',
                      prefixIcon: Icon(Icons.warning),
                      helperText:
                          'Alert will trigger when stock reaches this level',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Minimum threshold cannot be empty';
                      }
                      int? t = int.tryParse(value);
                      if (t == null) {
                        return 'Please enter a valid number';
                      }
                      if (t < 0) {
                        return 'Threshold cannot be negative';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 30),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  if (_formKey.currentState!.validate()) {
                                    _saveProduct(provider, isEdit);
                                  }
                                },
                          icon: Icon(isEdit ? Icons.update : Icons.add_circle),
                          label:
                              Text(isEdit ? 'Update Product' : 'Add Product'),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close),
                        label: Text('Cancel'),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: Colors.grey[300],
                          foregroundColor: Colors.black87,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }

  void _saveProduct(ProductProvider provider, bool isEdit) {
    setState(() => _isLoading = true);

    String name = _nameController.text.trim();
    String category = _categoryController.text.trim();
    int quantity = int.parse(_quantityController.text.trim());
    int minThreshold = int.parse(_minThresholdController.text.trim());

    Product product = Product(
      id: widget.product?.id ?? DateTime.now().toString(),
      name: name,
      category: category,
      quantity: quantity,
      minThreshold: minThreshold,
    );

    if (isEdit) {
      provider.updateProduct(product);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Product updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      provider.addProduct(product);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Product added successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }

    setState(() => _isLoading = false);
    Navigator.pop(context);
  }
}
