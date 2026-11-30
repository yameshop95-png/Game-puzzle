import 'package:flutter/material.dart';

import '../../services/entitlement_service.dart';
import '../../services/store_service.dart';

/// The store screen (contract S3-02, SA-ST-5):
/// one pack, the Level 1 Pack. All display copy
/// is pinned here — nothing is taken from the
/// store product — and the price on the buy
/// button is the store's own formatted string,
/// used verbatim (SA-ST-1). The screen is
/// standalone: its services and the config IDs
/// arrive through the constructor and the shell
/// does the wiring (SA-ST-8).
///
/// Outcomes (SA-ST-6): a purchase keeps the user
/// on this screen — the card flips to Owned with
/// a confirmation; a cancellation is silent; a
/// failure and a pending payment each get their
/// pinned message. There is deliberately no
/// Restore button yet — that is S3-03 (SA-ST-7).
class StoreScreen extends StatefulWidget {
  final StoreService storeService;
  final EntitlementService entitlementService;
  final String productId;
  final String entitlementId;

  const StoreScreen({
    super.key,
    required this.storeService,
    required this.entitlementService,
    required this.productId,
    required this.entitlementId,
  });

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  bool _loading = true;
  bool _owned = false;
  bool _buying = false;
  StoreItem? _item;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });
    final owned = await widget.entitlementService.hasEntitlement(
      widget.entitlementId,
    );
    StoreItem? item;
    if (!owned) {
      item = await widget.storeService.loadProduct(widget.productId);
    }
    if (!mounted) return;
    setState(() {
      _owned = owned;
      _item = item;
      _loading = false;
    });
  }

  Future<void> _buy() async {
    if (_buying || _item == null) return;
    setState(() {
      _buying = true;
    });
    final outcome = await widget.storeService.purchase(widget.productId);
    if (!mounted) return;
    setState(() {
      _buying = false;
      if (outcome == PurchaseOutcome.purchased) {
        _owned = true;
      }
    });
    switch (outcome) {
      case PurchaseOutcome.purchased:
        _showMessage('Purchase complete.');
      case PurchaseOutcome.failed:
        _showMessage('Purchase failed. Check your connection and try again.');
      case PurchaseOutcome.pending:
        _showMessage(
          'Payment pending. The pack unlocks when payment completes.',
        );
      case PurchaseOutcome.cancelled:
        // Silent by design (contract S3-02, Phu 1).
        break;
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Store')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _packCard(context),
                ),
              ),
      ),
    );
  }

  Widget _packCard(BuildContext context) {
    final item = _item;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Level 1 Pack', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Unlock every Level 1 puzzle in all themes.'),
            const SizedBox(height: 16),
            if (_owned)
              const Text('Owned')
            else if (item != null)
              ElevatedButton(
                onPressed: _buying ? null : _buy,
                child: Text('Buy for ${item.priceString}'),
              )
            else ...[
              const Text('Store is unavailable right now.'),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: _load, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
