import 'package:flutter/material.dart';
import 'package:pinstruk/logic/struct_input.dart';

class CustomerHeaderDelegate extends SliverPersistentHeaderDelegate {
  final CustomerInput _customerInput;

  CustomerHeaderDelegate(this._customerInput);

  @override
  double get minExtent => 150;

  @override
  double get maxExtent => 150;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final sc = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: sc.surfaceContainer,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)], // Efek bayangan saat scroll
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _customerInput.name,
            decoration: const InputDecoration(labelText: "Nama Pelanggan"),
          ),
          TextField(
            controller: _customerInput.address,
            decoration: const InputDecoration(labelText: "Alamat"),
          ),
        ],
      ),
    );
  }
  
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => true;
}