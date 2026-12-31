// Opens every main screen on a small phone, in light and dark mode, with
// larger text. A layout that does not fit fails the test.
//
// To save pictures of the screens, set COLDSNAP_SHOTS to a folder first.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:coldsnap/core/theme/app_theme.dart';
import 'package:coldsnap/features/auth/presentation/login_screen.dart';
import 'package:coldsnap/features/auth/presentation/signup_screen.dart';
import 'package:coldsnap/features/inventory/data/product_repository.dart';
import 'package:coldsnap/features/inventory/presentation/add_product_screen.dart';
import 'package:coldsnap/features/inventory/presentation/inventory_screen.dart';
import 'package:coldsnap/features/inventory/presentation/product_detail_screen.dart';
import 'package:coldsnap/features/notifications/presentation/notifications_screen.dart';
import 'package:coldsnap/features/scan_receipt/data/vertex_ai_ocr_service.dart';
import 'package:coldsnap/features/scan_receipt/presentation/ocr_review_screen.dart';
import 'package:coldsnap/features/settings/presentation/business_profile_screen.dart';
import 'package:coldsnap/features/settings/presentation/info_screen.dart';
import 'package:coldsnap/features/settings/presentation/settings_screen.dart';
import 'package:coldsnap/features/shipments/data/shipment_repository.dart';
import 'package:coldsnap/features/shipments/presentation/create_shipment_screen.dart';
import 'package:coldsnap/features/shipments/presentation/receipt_preview_screen.dart';
import 'package:coldsnap/features/shipments/presentation/shipment_review_screen.dart';
import 'package:coldsnap/models/product.dart';
import 'package:coldsnap/models/shipment.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _phone = Size(360, 640);
final String? _shotFolder = Platform.environment['COLDSNAP_SHOTS'];

const _products = [
  Product(id: '1', name: 'Vanilla Tub 1L', quantity: 24, price: 120),
  Product(id: '2', name: 'Chocolate Bar', quantity: 6, price: 35.5),
  Product(
    id: '3',
    name: 'Mango Sorbet Family Size Party Pack',
    quantity: 0,
    price: 1250,
  ),
];

final _items = [
  ShipmentItem(product: _products[0], quantity: 3),
  ShipmentItem(product: _products[1], quantity: 2),
];

Future<void> _loadFonts() async {
  final manifest = {
    'Nunito': ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'],
    'Quicksand': ['Medium', 'SemiBold', 'Bold'],
  };
  for (final MapEntry(key: family, value: weights) in manifest.entries) {
    final loader = FontLoader(family);
    for (final weight in weights) {
      loader.addFont(rootBundle.load('assets/fonts/$family-$weight.ttf'));
    }
    await loader.load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

void main() {
  late ProductRepository products;
  late ShipmentRepository shipments;

  setUpAll(_loadFonts);

  setUp(() async {
    SharedPreferences.setMockInitialValues({'business_name': 'Frosty'});
    final firestore = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'owner'),
    );
    products = ProductRepository(firestore: firestore, auth: auth);
    shipments = ShipmentRepository(firestore: firestore, auth: auth);
    for (final product in _products) {
      await firestore
          .doc('users/owner/products/${product.id}')
          .set(product.toFirestore());
    }
  });

  Future<void> open(
    WidgetTester tester,
    Widget screen, {
    ThemeMode mode = ThemeMode.light,
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = _phone * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    // SVG files load outside the test clock.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> savePicture(WidgetTester tester, String name) async {
    if (_shotFolder == null) return;
    final boundary = tester.firstRenderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File(
        '$_shotFolder/$name.png',
      ).writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  final screens = <String, Widget Function()>{
    'login': () => const LoginScreen(),
    'signup': () => const SignupScreen(),
    'inventory': () => InventoryScreen(repository: products),
    'product': () =>
        ProductDetailScreen(product: _products[1], repository: products),
    'add_product': () => AddProductScreen(repository: products),
    'low_stock': () => NotificationsScreen(repository: products),
    'ocr_review': () => OcrReviewScreen(
      repository: products,
      extractedProducts: [
        LegacyExtractedProduct(
          name: 'Vanilla Tub 1L',
          quantity: 10,
          price: 120,
          confidence: 0.5,
        ),
      ],
      receiptImage: File('missing.jpg'),
      rawText: 'Vanilla Tub 1L 10 120.00',
      scannedOnDevice: true,
    ),
    'create_shipment': () => CreateShipmentScreen(repository: products),
    'review_shipment': () => ShipmentReviewScreen(
      customerName: 'Aling Nena',
      items: _items,
      totalAmount: 431,
      repository: shipments,
    ),
    'receipt': () => ReceiptPreviewScreen(
      shipment: Shipment(
        id: 'abc123def456',
        customerName: 'Aling Nena',
        items: _items,
        totalAmount: 431,
        shipmentDate: DateTime(2026, 12, 23),
        status: ShipmentStatus.completed,
      ),
    ),
    'settings': () => const SettingsScreen(),
    'business': () => const BusinessProfileScreen(),
    'help': () => const InfoScreen.help(),
    'privacy': () => const InfoScreen.privacy(),
  };

  for (final MapEntry(key: name, value: build) in screens.entries) {
    testWidgets('$name fits, light', (tester) async {
      await open(tester, build());
      await savePicture(tester, '${name}_light');
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });
    testWidgets('$name fits, dark with large text', (tester) async {
      await open(tester, build(), mode: ThemeMode.dark, textScale: 1.3);
      await savePicture(tester, '${name}_dark');
    });
  }

  testWidgets('customer, products, and review lead to a saved shipment', (
    tester,
  ) async {
    await open(tester, CreateShipmentScreen(repository: products));
    await tester.enterText(find.byType(TextField), 'Aling Nena');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Products'));
    await tester.pumpAndSettle();
    expect(find.text('Vanilla Tub 1L'), findsOneWidget);
    expect(
      find.text('Mango Sorbet Family Size Party Pack'),
      findsNothing,
      reason: 'products without stock cannot be shipped',
    );

    await tester.tap(find.text('Vanilla Tub 1L'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add 1 product'));
    await tester.pumpAndSettle();
    expect(find.text('Review Shipment'), findsOneWidget);
  });

  testWidgets('creating a shipment takes the stock out', (tester) async {
    await open(
      tester,
      ShipmentReviewScreen(
        customerName: 'Aling Nena',
        items: _items,
        totalAmount: 431,
        repository: shipments,
      ),
    );
    await tester.tap(find.text('Create Shipment'));
    await tester.pumpAndSettle();
    expect(find.byType(ReceiptPreviewScreen), findsOneWidget);
    final stock = {
      for (final p in await products.watchProducts().first) p.id: p.quantity,
    };
    expect(stock, {'1': 21, '2': 4, '3': 0});
  });

  testWidgets('scanned rows are checked, then saved', (tester) async {
    await open(tester, screens['ocr_review']!());
    final name = find.widgetWithText(TextFormField, 'Product name');
    await tester.enterText(name, '');
    final save = find.byType(ElevatedButton).last;
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect((await products.watchProducts().first), hasLength(3));

    await tester.enterText(name, 'Ube Cone');
    await tester.tap(save);
    await tester.pump(const Duration(seconds: 1));
    final all = await products.watchProducts().first;
    expect(all.singleWhere((p) => p.name == 'Ube Cone').quantity, 10);
  });

  // The scan screen clears the receipt on `true`, so the same stock cannot be
  // added twice.
  testWidgets('saving scanned products reports the receipt as done', (
    tester,
  ) async {
    bool? saved;
    await open(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => saved = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => screens['ocr_review']!()),
          ),
          child: const Text('Scan'),
        ),
      ),
    );
    await tester.tap(find.text('Scan'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byType(ElevatedButton).last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(saved, isTrue);
  });
}
