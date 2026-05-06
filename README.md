# Smart Inventory & Stock Replenishment App - Flutter

A comprehensive Flutter-based mobile application designed to help small retail stores, labs, and campus facilities manage inventory efficiently with offline-first support and real-time stock tracking.

## Project Overview

This app solves critical inventory management challenges:
- **Stock Shortages**: Delayed tracking prevention with real-time updates
- **Overstocking**: Demand visibility through usage patterns
- **Manual Errors**: Digital tracking eliminates spreadsheet mistakes
- **No Insights**: Real-time stock movement visibility

## Features

### ✅ Task 1: Product Management Module (COMPLETED)

#### Core Functionality
- ✅ **Add Products**: Create new inventory items with all required details
- ✅ **Edit Products**: Modify existing product information
- ✅ **Delete Products**: Remove products with confirmation dialog
- ✅ **Product Fields**: Name, Category, Quantity, Minimum Threshold

#### Advanced Features
- ✅ **Product Management Screen**: Dedicated interface to manage all products
- ✅ **Color-Coded Status**: Visual indicators for stock levels
  - 🟢 Green: Available (Quantity > Minimum Threshold)
  - 🟡 Orange: Low Stock (Quantity ≤ Minimum Threshold)
  - 🔴 Red: Out of Stock (Quantity = 0)
- ✅ **Input Validation**: Comprehensive form validation
  - Prevents empty fields
  - Validates numeric inputs
  - Prevents negative stock values
- ✅ **Error Handling**: Meaningful error messages and user feedback
- ✅ **Offline Storage**: Hive database for local data persistence
- ✅ **Dashboard Integration**: Quick access buttons and alerts

### 📋 Planned Features (Future Tasks)
- Stock Update Module (Track stock in/out)
- Low Stock Alert System
- Inventory Dashboard Enhancements
- Stock History & Logs
- Search & Filter Module
- Offline Sync with Backend

## Project Structure

```
lib/
├── main.dart                           # App entry point & routing
├── models/
│   ├── product.dart                   # Product data model
│   ├── product_adapter.dart           # Hive adapter for storage
│   ├── stock_log.dart                 # Stock transaction model
│   └── stock_log_adapter.dart         # Hive adapter for logs
├── providers/
│   └── product_provider.dart          # State management (Provider)
└── screens/
    ├── dashboard_screen.dart          # Home/Dashboard
    ├── product_management_screen.dart # Main product management
    ├── add_product_screen.dart        # Add/Edit product form
    ├── stock_update_screen.dart       # Stock updates (placeholder)
    ├── stock_history_screen.dart      # Transaction history (placeholder)
    └── search_filter_screen.dart      # Search/filter (placeholder)
```

## Tech Stack

- **Framework**: Flutter 3.0+
- **Language**: Dart
- **State Management**: Provider (v6.0.5)
- **Local Database**: Hive
- **UI**: Material Design 3

## Installation & Setup

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK (included with Flutter)
- Android Studio / Xcode (for emulator)

### Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd inventory_management_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters**
   ```bash
   flutter pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## How to Use - Task 1: Product Management

### Adding a Product
1. Open the app (Dashboard screen)
2. Click "Manage Products" button or use FAB
3. Enter product details:
   - Product Name (required, min 2 chars)
   - Category (required, min 2 chars)
   - Quantity Available (non-negative integer)
   - Minimum Threshold Level (non-negative integer)
4. Click "Add Product"
5. Product appears in the management screen

### Editing a Product
1. Navigate to Product Management screen
2. Tap the menu button (three dots) on a product
3. Select "Edit"
4. Modify the information
5. Click "Update Product"

### Deleting a Product
1. Go to Product Management screen
2. Tap menu button on the product
3. Select "Delete"
4. Confirm in the dialog
5. Product is removed

### Managing Your Inventory
- **Dashboard**: View summary statistics and low-stock alerts
- **Product Management**: See all products with status indicators
- **Quick Actions**: Fast shortcuts to common operations

## File Description - Task 1

### Models
- **`product.dart`**: Core Product class with serialization methods
- **`product_adapter.dart`**: Hive binary adapter for efficient storage

### Providers
- **`product_provider.dart`**: State management handling:
  - Product CRUD operations
  - Stock status filtering
  - Category management

### Screens
- **`product_management_screen.dart`**: 
  - Lists all products
  - Provides edit/delete options
  - Shows color-coded status
  - Empty state handling

- **`add_product_screen.dart`**:
  - Beautiful form with validated inputs
  - Support for both add and edit modes
  - Real-time validation feedback
  - Loading state management

- **`dashboard_screen.dart`**:
  - Statistics cards (enhanced)
  - Quick action buttons
  - Low stock alerts section

## Validation & Error Handling

### Field Validation
| Field | Rules | Error Message |
|-------|-------|---------------|
| Name | Non-empty, 2+ chars | "Product name must be at least 2 characters" |
| Category | Non-empty, 2+ chars | "Category must be at least 2 characters" |
| Quantity | Valid integer, ≥ 0 | "Quantity cannot be negative" |
| Threshold | Valid integer, ≥ 0 | "Threshold cannot be negative" |

### Error Handling
- ✅ Invalid form submission blocked
- ✅ Deletion confirmation dialog
- ✅ Success feedback via SnackBar
- ✅ Loading states during operations
- ✅ Empty state UI for no products

## Offline Support

- ✅ All data stored locally using Hive
- ✅ Full functionality without internet connection
- ✅ Data persists across app sessions
- ✅ Ready for future sync integration

## Database Schema (Hive)

### Products Box
```
Key: Product ID (String)
Value: Product object
  - id: String (unique)
  - name: String
  - category: String
  - quantity: int
  - minThreshold: int
```

## Next Steps (Task 2+)

1. **Stock Update Module**
   - Record stock in/out transactions
   - Update product quantities
   - Prevent negative stock

2. **Low Stock Alert System**
   - Real-time notifications
   - Alert triggers

3. **Inventory Dashboard**
   - Enhanced visualizations
   - Trending data

## Testing

### Manual Testing Checklist for Task 1
- [ ] Add product with valid data
- [ ] Try adding product with empty fields (should fail)
- [ ] Try adding product with negative quantity (should fail)
- [ ] Edit an existing product
- [ ] Delete a product and confirm dialog
- [ ] Verify color indicators work correctly
- [ ] Close and reopen app (verify data persistence)
- [ ] Navigate between all screens
- [ ] Check empty state when no products

## Known Limitations

- Firebase integration not yet implemented (planned for future)
- Barcode scanning not yet available
- Bulk import/export not available
- Image attachments for products not available

## Contributing

To contribute to this project:
1. Create a feature branch
2. Make your changes
3. Test thoroughly
4. Create a pull request

## License

This project is created for educational purposes.

## Support

For issues or questions, please create an issue in the repository.

---

**Current Status**: ✅ Task 1 - Product Management Module Complete

**Last Updated**: May 6, 2026

**Version**: 1.0.0 (Initial - Product Management)