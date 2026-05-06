import 'package:hive/hive.dart';

import 'stock_log.dart';

class StockLogAdapter extends TypeAdapter<StockLog> {
  @override
  final int typeId = 1;

  @override
  StockLog read(BinaryReader reader) {
    return StockLog(
      id: reader.readString(),
      productId: reader.readString(),
      type: reader.readString(),
      quantity: reader.readInt(),
      date: DateTime.parse(reader.readString()),
    );
  }

  @override
  void write(BinaryWriter writer, StockLog obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.productId);
    writer.writeString(obj.type);
    writer.writeInt(obj.quantity);
    writer.writeString(obj.date.toIso8601String());
  }
}
