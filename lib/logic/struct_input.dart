import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_helper.dart';
import 'package:pinstruk/models/database_model.dart';

class ItemInput {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController qtyController = TextEditingController(text: "1");
  final TextEditingController priceController = TextEditingController(text: "0");

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
    priceController.dispose();
  }
}

class CustomerInput {
  final TextEditingController name = TextEditingController();
  final TextEditingController address = TextEditingController();

  void dispose() {
    name.dispose();
    address.dispose();
  }
}

void SaveToDatabase(CustomerInput customerInput, List<ItemInput> _itemInputs) async {

  String name = customerInput.name.text;
  String address = customerInput.address.text;

  double totalPrice = 0;
  List<Items> fixedItemList = [];

  for (var input in _itemInputs) {
    double prices = double.tryParse(input.priceController.text) ?? 0;

    fixedItemList.add(Items(
      order_id: 0, 
      item_name: input.nameController.text, 
      quantity: input.qtyController.text, 
      price: prices, 
      date: DateTime.now().toIso8601String().substring(0, 10),
    ));

    totalPrice += prices;
  }

  final customerData = Customers(
    customer_name: name, 
    customer_address: address, 
    date: DateTime.now().toIso8601String().substring(0, 10), 
    total_price: totalPrice,
  );

  await DatabaseHelper.instance.saveFullOrder(customerData, fixedItemList);
}