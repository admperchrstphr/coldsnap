import 'dart:async';

import 'package:coldsnap/core/utils/firestore_write.dart';
import 'package:coldsnap/core/utils/formatters.dart';
import 'package:coldsnap/features/inventory/data/product_repository.dart';
import 'package:coldsnap/features/shipments/data/shipment_repository.dart';
import 'package:coldsnap/models/product.dart';
import 'package:coldsnap/models/shipment.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProductRepository products;
  late ShipmentRepository shipments;

  setUp(() {
    final firestore = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'owner'),
    );
    products = ProductRepository(firestore: firestore, auth: auth);
    shipments = ShipmentRepository(firestore: firestore, auth: auth);
  });

  Future<Product> addStock(String name, int quantity, {double price = 100}) =>
      products.addProduct(
        Product(id: '', name: name, quantity: quantity, price: price),
      );

  Shipment shipmentOf(Map<Product, int> lines) => Shipment(
    id: '',
    customerName: 'Aling Nena',
    items: [
      for (final line in lines.entries)
        ShipmentItem(product: line.key, quantity: line.value),
    ],
    totalAmount: 0,
    shipmentDate: DateTime(2026, 12, 23),
  );

  group('receiveStock', () {
    test('adds new products and tops up matches ignoring case', () async {
      await addStock('Mango Sorbet', 5);

      final result = await products.receiveStock(const [
        ReceivedItem(name: ' mango  sorbet ', quantity: 6, price: 150),
        ReceivedItem(name: 'Ube Cone', quantity: 40, price: 22.25),
      ]);

      expect(result.added, 1);
      expect(result.restocked, 1);
      final all = await products.watchProducts().first;
      expect(
        {for (final p in all) p.name: p.quantity},
        {'Mango Sorbet': 11, 'Ube Cone': 40},
      );
      expect(all.first.price, 100, reason: 'existing price is kept');
    });

    test('joins repeated receipt lines and fills a missing price', () async {
      await addStock('Vanilla', 1, price: 0);

      await products.receiveStock(const [
        ReceivedItem(name: 'Vanilla', quantity: 2),
        ReceivedItem(name: 'VANILLA', quantity: 3, price: 120),
      ]);

      final all = await products.watchProducts().first;
      expect(all.single.quantity, 6);
      expect(all.single.price, 120);
    });
  });

  group('createShipment', () {
    test('saves the shipment and lowers stock', () async {
      final mango = await addStock('Mango', 10);
      final ube = await addStock('Ube', 4);

      final saved = await shipments.createShipment(
        shipmentOf({mango: 3, ube: 4}),
      );

      expect(saved.id, isNotEmpty);
      expect((await products.getProduct(mango.id))!.quantity, 7);
      expect(await products.getProduct(ube.id), isNull);
      expect(await shipments.watchShipments().first, hasLength(1));
    });

    test('changes nothing when one product is short', () async {
      final mango = await addStock('Mango', 10);
      final ube = await addStock('Ube', 2);

      await expectLater(
        shipments.createShipment(shipmentOf({mango: 3, ube: 5})),
        throwsA(isA<InsufficientStockException>()),
      );

      expect((await products.getProduct(mango.id))!.quantity, 10);
      expect(await shipments.watchShipments().first, isEmpty);
    });
  });

  test('settleWrite stops waiting for a server that never answers', () async {
    final offline = Completer<void>().future;
    await settleWrite(offline, wait: const Duration(milliseconds: 10));
  });

  test('settleWrite passes on errors', () {
    expect(settleWrite(Future.error(StateError('denied'))), throwsStateError);
  });

  test('formatters', () {
    expect(formatPeso(1234567.5), '₱1,234,567.50');
    expect(formatPeso(35.5), '₱35.50');
    expect(formatCount(1, 'box', 'boxes'), '1 box');
    expect(formatCount(0, 'product'), '0 products');
    expect(
      formatReceiptNumber('a1b2c3d4', DateTime(2026, 1, 5)),
      'CS-20260105-A1B2C3',
    );
  });
}
