// ignore_for_file: non_constant_identifier_names

class Customers {
  final int? id;
  final String? customer_name; // Dibuat nullable agar bisa partial
  final String? customer_address;
  final String? date;
  final int? total_price;
  final int? is_exported;

  Customers({
    this.id,
    this.customer_name,
    this.customer_address,
    this.date,
    this.total_price,
    this.is_exported
  });

  // Fungsi sakti untuk copy data lama dan ganti yang baru saja
  Customers copyWith({
    int? id,
    String? customer_name,
    String? customer_address,
    String? date,
    int? total_price,
    int? is_exported
  }) {
    return Customers(
      id: id ?? this.id,
      customer_name: customer_name ?? this.customer_name,
      customer_address: customer_address ?? this.customer_address,
      date: date ?? this.date,
      total_price: total_price ?? this.total_price,
      is_exported: is_exported ?? this.is_exported
    );
  }

  // Modifikasi toMap agar mengabaikan field yang null
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (customer_name != null) map['customer_name'] = customer_name;
    if (customer_address != null) map['customer_address'] = customer_address;
    if (date != null) map['date'] = date;
    if (total_price != null) map['total_price'] = total_price;
    if (is_exported != null) map['is_exported'] = is_exported;
    return map;
  }
}

class Items {
  final int? id;
  final int order_id;
  final String item_name;
  final String quantity;
  final int price;
  final String date;
  final int is_purchased;
  final String? customerName;

  Items({
    this.id,
    required this.order_id,
    required this.item_name,
    required this.quantity,
    required this.price,
    required this.date,
    this.is_purchased = 0,
    this.customerName,
  });

  Items copyWith({
      int? id,
      int? order_id,
      String? item_name,
      String? quantity,
      int? price,
      String? date,
      int? is_purchased,
      String? customerName,
    }) {
    return Items(
      id: id ?? this.id,
      order_id: order_id ?? this.order_id,
      item_name: item_name ?? this.item_name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      date: date ?? this.date,
      is_purchased: is_purchased ?? this.is_purchased,
      customerName: customerName ?? this.customerName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': order_id,
      'item_name': item_name,
      'quantity': quantity,
      'date': date,
      'price': price,
      'is_purchased': is_purchased,
    };
  }

  factory Items.fromMap(Map<String, dynamic> map) {
    return Items(
      id: map['id'],
      order_id: map['order_id'], 
      item_name: map['item_name'], 
      quantity: map['quantity'],
      price: map['price'],
      date: map['date'], 
      is_purchased: map['is_purchased'] ?? 0,
      customerName: map['customer_name'],
    );
  }
}