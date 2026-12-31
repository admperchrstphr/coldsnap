import 'dart:io';

import 'package:coldsnap/features/receipts/data/receipt_repository.dart';
import 'package:coldsnap/features/shipments/data/receipt_pdf_service.dart';
import 'package:coldsnap/features/shipments/data/shipment_repository.dart';
import 'package:coldsnap/features/shipments/presentation/shipment_list_tab.dart';
import 'package:coldsnap/models/product.dart';
import 'package:coldsnap/models/shipment.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Shipment shipment({
    String customer = 'Aling Nena',
    DateTime? date,
    int itemCount = 1,
  }) => Shipment(
    id: 'abc123def456',
    customerName: customer,
    items: [
      for (var i = 1; i <= itemCount; i++)
        ShipmentItem(
          product: Product(
            id: '$i',
            name: 'Piña Colada Tub $i',
            quantity: 500,
            price: 1250.5,
          ),
          quantity: i,
        ),
    ],
    totalAmount: 1250.5 * itemCount * (itemCount + 1) / 2,
    shipmentDate: date ?? DateTime(2026, 12, 23),
    status: ShipmentStatus.completed,
  );

  test('receipts are newest first and leave out cancelled ones', () async {
    final firestore = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'owner'),
    );
    final receipts = ReceiptRepository(firestore: firestore, auth: auth);
    final shipments = firestore.collection('users/owner/shipments');
    for (final (customer, day) in [('Old', 1), ('New', 20), ('Middle', 10)]) {
      await shipments
          .doc(customer)
          .set(
            shipment(
              customer: customer,
              date: DateTime(2026, 12, day),
            ).toFirestore(),
          );
    }

    await receipts.deleteReceipt('Middle');

    final names = (await receipts.watchReceipts().first).map(
      (receipt) => receipt.customerName,
    );
    expect(names, ['New', 'Old']);

    final all = await ShipmentRepository(
      firestore: firestore,
      auth: auth,
    ).watchShipments().first;
    expect(all, hasLength(3), reason: 'the shipment itself is kept');
  });

  test('this week starts on Monday', () {
    final wednesday = DateTime(2026, 12, 23, 9);
    bool inWeek(DateTime date) =>
        ShipmentPeriod.week.contains(date, today: wednesday);
    expect(inWeek(DateTime(2026, 12, 21)), isTrue);
    expect(inWeek(DateTime(2026, 12, 20, 23, 59)), isFalse);
  });

  test('a long receipt becomes a PDF', () async {
    SharedPreferences.setMockInitialValues({
      'business_name': 'Frosty Suppliers',
      'business_address': '12 Mabini St, Quezon City',
    });
    final bytes = await ReceiptPdfService().generateReceiptPdf(
      shipment(itemCount: 60),
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');

    // Set COLDSNAP_SHOTS to a folder to look at the result.
    final folder = Platform.environment['COLDSNAP_SHOTS'];
    if (folder != null) {
      File('$folder/receipt.pdf').writeAsBytesSync(bytes);
    }
  });
}
