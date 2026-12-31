import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/product_avatar.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../models/shipment.dart';
import '../../inventory/data/product_repository.dart';
import 'product_picker_sheet.dart';
import 'shipment_review_screen.dart';
import 'shipment_summary.dart';

/// Builds a shipment in two short steps: who it is for, then what goes in it.
/// Nothing is saved here; [ShipmentReviewScreen] does that after a last check.
class CreateShipmentScreen extends StatefulWidget {
  /// Only passed in by tests.
  final ProductRepository? repository;

  const CreateShipmentScreen({super.key, this.repository});

  @override
  State<CreateShipmentScreen> createState() => _CreateShipmentScreenState();
}

class _CreateShipmentScreenState extends State<CreateShipmentScreen> {
  static const int _maxNameLength = 80;

  late final ProductRepository _repository =
      widget.repository ?? ProductRepository();
  final _formKey = GlobalKey<FormState>();
  final _customerController = TextEditingController();
  final List<ShipmentItem> _items = [];
  bool _isChoosingCustomer = true;

  String get _customerName => _customerController.text.trim();

  double get _totalAmount =>
      _items.fold(0, (total, item) => total + item.lineTotal);

  @override
  void dispose() {
    _customerController.dispose();
    super.dispose();
  }

  void _continueToProducts() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isChoosingCustomer = false);
  }

  Future<void> _addProducts() async {
    final picked = await ProductPickerSheet.show(
      context,
      repository: _repository,
      excludedIds: _items.map((item) => item.product.id).toSet(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _items.addAll(
        picked.map((product) => ShipmentItem(product: product, quantity: 1)),
      );
    });
  }

  void _review() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ShipmentReviewScreen(
          customerName: _customerName,
          // Copies, so later edits here cannot change what is being reviewed.
          items: _items
              .map(
                (item) => ShipmentItem(
                  product: item.product,
                  quantity: item.quantity,
                ),
              )
              .toList(),
          totalAmount: _totalAmount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // From the product step, Back returns to the customer step.
      canPop: _isChoosingCustomer,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _isChoosingCustomer = true);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _isChoosingCustomer ? 'New shipment' : _customerName,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: _isChoosingCustomer
            ? _buildCustomerStep()
            : _items.isEmpty
            ? _buildNoProducts()
            : _buildProductList(),
        bottomNavigationBar: _isChoosingCustomer || _items.isEmpty
            ? null
            : BottomActionBar(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TotalRow(_totalAmount),
                    const SizedBox(height: 12),
                    PrimaryButton(label: 'Review Shipment', onPressed: _review),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCustomerStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: ClayIconTile(ClayIcons.user, size: 104)),
            const SizedBox(height: 24),
            const Text(
              'Who is this shipment for?',
              textAlign: TextAlign.center,
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _customerController,
              autofocus: true,
              maxLength: _maxNameLength,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _continueToProducts(),
              decoration: const InputDecoration(
                labelText: 'Customer name',
                hintText: "Maria's Cafe",
                counterText: '',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter a customer name'
                  : null,
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Continue', onPressed: _continueToProducts),
          ],
        ),
      ),
    );
  }

  Widget _buildNoProducts() {
    return StateMessage(
      icon: ClayIcons.iceCream,
      title: 'What are you sending?',
      message: 'Pick products from your inventory.',
      action: ElevatedButton.icon(
        onPressed: _addProducts,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Products'),
      ),
    );
  }

  Widget _buildProductList() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final item in _items)
          Padding(
            key: ValueKey(item.product.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: _ShipmentItemCard(
              item: item,
              onQuantityChanged: (quantity) =>
                  setState(() => item.quantity = quantity),
              onRemove: () => setState(() => _items.remove(item)),
            ),
          ),
        OutlinedButton.icon(
          onPressed: _addProducts,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add more products'),
        ),
      ],
    );
  }
}

/// One product in the shipment, with its quantity and line total.
class _ShipmentItemCard extends StatelessWidget {
  final ShipmentItem item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  const _ShipmentItemCard({
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Column(
        children: [
          Row(
            children: [
              ProductAvatar(name: product.name, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: AppTextStyles.productName),
                    Text(
                      '${formatPeso(product.price)} · '
                      '${product.quantity} in stock',
                      style: AppTextStyles.body.muted(context),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove ${product.name}',
                icon: const Icon(Icons.close_rounded),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              QuantityStepper(
                value: item.quantity,
                max: product.quantity,
                onChanged: onQuantityChanged,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    formatPeso(item.lineTotal),
                    textAlign: TextAlign.end,
                    style: AppTextStyles.number,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
