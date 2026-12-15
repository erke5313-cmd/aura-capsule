import 'product.dart';

class CapsuleItem {
  final Product product;
  final int quantity;
  final String note;

  const CapsuleItem({required this.product, this.quantity = 1, this.note = ''});

  double get subtotal => product.price * quantity;

  CapsuleItem copyWith({Product? product, int? quantity, String? note}) {
    return CapsuleItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
    );
  }

  factory CapsuleItem.fromJson(Map<String, dynamic> json) {
    return CapsuleItem(
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      note: json['note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'product': product.toJson(), 'quantity': quantity, 'note': note};
  }
}
