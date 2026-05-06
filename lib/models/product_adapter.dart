import 'package:hive/hive.dart';

import 'product.dart';

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 0;

  @override
  Product read(BinaryReader reader) {
    return Product(
      id: reader.readString(),
      name: reader.readString(),
      category: reader.readString(),
      quantity: reader.readInt(),
      minThreshold: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.category);
    writer.writeInt(obj.quantity);
    writer.writeInt(obj.minThreshold);
  }
}
