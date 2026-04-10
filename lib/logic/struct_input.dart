import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_service.dart';
import 'package:pinstruk/models/database_model.dart';

class ItemInput {
  final int isPurchased;
  final TextEditingController nameController;
  final TextEditingController qtyController;
  final TextEditingController priceController;

  // Modify the constructor to accept optional initial values
  ItemInput({
    this.isPurchased = 0, 
    String? initialName, 
    String? initialQty, 
    String? initialPrice
    }) 
      : nameController = TextEditingController(text: initialName ?? ""),
        qtyController = TextEditingController(text: initialQty ?? ""),
        priceController = TextEditingController(text: initialPrice ?? "0");

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
    priceController.dispose();
  }
}

class CustomerInput {
  final TextEditingController name;
  final TextEditingController address;

  CustomerInput({String? initialName, String? initialAddress})
    : name = TextEditingController(text: initialName ?? ""),
      address = TextEditingController(text: initialAddress ?? "");

  void dispose() {
    name.dispose();
    address.dispose();
  }
}

Future<Map<String, dynamic>> _prepareOrderData(
    int? id, CustomerInput customerInput, List<ItemInput> itemInputs) async {
  
  String name = customerInput.name.text;
  String address = customerInput.address.text;
  String currentDate = DateTime.now().toIso8601String().substring(0, 10);

  int totalPrice = 0;
  List<Items> items = [];

  for (var input in itemInputs) {
    int price = int.tryParse(input.priceController.text) ?? 0;

    items.add(Items(
      order_id: id ?? 0, 
      item_name: input.nameController.text,
      quantity: input.qtyController.text,
      price: price,
      date: currentDate,
      is_purchased: input.isPurchased,
    ));

    totalPrice += price;
  }

  final customer = Customers(
    id: id, // Bisa null jika data baru
    customer_name: name,
    customer_address: address,
    date: currentDate,
    total_price: totalPrice,
  );

  return {'customer': customer, 'items': items};
}

Future<int> saveToDatabase(CustomerInput customerInput, List<ItemInput> itemInputs) async {
  final prepared = await _prepareOrderData(null, customerInput, itemInputs);
  final DatabaseService dbService = DatabaseService();
  
  return await dbService.saveFullOrder(
    prepared['customer'] as Customers, 
    prepared['items'] as List<Items>
  );
}

Future<void> confirmChange(int existingId, CustomerInput customerInput, List<ItemInput> itemInputs) async {
  final prepared = await _prepareOrderData(existingId, customerInput, itemInputs);
  final DatabaseService dbService = DatabaseService();
  
  await dbService.updateCustomerData(
    prepared['customer'] as Customers, 
    prepared['items'] as List<Items>
  );
}

Future<void> itemIsPurchased(Items item) async {
  final DatabaseService dbService = DatabaseService();

  // Tentukan status baru (Toggle): jika 1 jadi 0, jika 0 jadi 1
  int newStatus = (item.is_purchased == 1) ? 0 : 1;

  // Gunakan copyWith agar ID dan data lainnya tetap sama, hanya status yang berubah
  final updatedItem = item.copyWith(is_purchased: newStatus);

  await dbService.isPurchaseTrue(updatedItem);
}