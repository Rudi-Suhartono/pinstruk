class Customers {
  final int? id;
  final String customer_name;
  final String customer_address;
  final String date;
  final double total_price;

  Customers({
    this.id,
    required this.customer_name,
    required this.customer_address,
    required this.date,
    required this.total_price,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_name': customer_name,
      'customer_address': customer_address,
      'date': date,
      'total_price': total_price,
    };
  }

  factory Customers.fromMap(Map<String, dynamic> map) {
    return Customers(
      id: map['id'],
      customer_name: map['customer_name'], 
      customer_address: map['customer_address'], 
      date: map['date'], 
      total_price: map['total_price']
    );
  }
}

class Items {
  final int? id;
  final int order_id;
  final String item_name;
  final String quantity;
  final double price;
  final String date;

  Items({
    this.id,
    required this.order_id,
    required this.item_name,
    required this.quantity,
    required this.price,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': order_id,
      'item_name': item_name,
      'quantity': quantity,
      'date': date,
      'price': price,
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
    );
  }
}