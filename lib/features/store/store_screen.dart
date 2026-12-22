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
/// pinned message.
///
/// Restore (contract S3-03, SA-SR-1/2/3): a
/// TextButton labelled exactly "Restore" sits
/// below the card in every state once loading
/// finishes (the Maestro flow taps that label).
/// A restored outcome flips the card to Owned
/// directly — no product reload, no second
/// entitlement query — and confirms; the other
/// two outcomes only show their pinned message
/// and never change the card. One shared busy
/// flag locks Buy, Restore and Retry while a
/// purchase or a restore is in flight. The
/// column scrolls: at 200% text on a short
/// screen the card plus both buttons can exceed
/// the viewport.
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

class _StoreScreenState extends State<StoreScreen> with WidgetsBindingObserver {
  bool _loading = true;
  bool _owned = false;
  bool _busy = false;
  StoreItem? _item;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// A pending payment can complete while this screen stays open;
  /// re-check the entitlement when the app comes back to the
  /// foreground so the card can flip to Owned on its own
  /// (audit 22/12/2026, goi 4).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_owned && !_busy && !_loading) {
      _recheckOwned();
    }
  }

  Future<void> _recheckOwned() async {
    final owned = await widget.entitlementService.hasEntitlement(
      widget.entitlementId,
    );
    if (!mounted) return;
    if (owned) {
      setState(() {
        _owned = true;
      });
    }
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
    if (_busy || _item == null) return;
    setState(() {
      _busy = true;
    });
    final outcome = await widget.storeService.purchase(widget.productId);
    if (!mounted) return;
    var owned = outcome == PurchaseOutcome.purchased;
    if (outcome == PurchaseOutcome.failed) {
      // Play may have taken the payment while the SDK call failed
      // (e.g. network lost after purchase): re-check the
      // entitlement once before reporting failure
      // (audit 22/12/2026, goi 4).
      owned = await widget.entitlementService.hasEntitlement(
        widget.entitlementId,
      );
      if (!mounted) return;
    }
    setState(() {
      _busy = false;
      if (owned) {
        _owned = true;
      }
    });
    switch (outcome) {
      case PurchaseOutcome.purchased:
        _showMessage('Purchase complete.');
      case PurchaseOutcome.failed:
        if (owned) {
          _showMessage('Purchase complete.');
        } else {
          _showMessage(
            'Purchase failed. Check your connection and try again.',
          );
        }
      case PurchaseOutcome.pending:
        _showMessage(
          'Payment pending. The pack unlocks when payment completes.',
        );
      case PurchaseOutcome.cancelled:
        // Silent by design (contract S3-02, Phu 1).
        break;
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() {
      _busy = true;
    });
    final outcome = await widget.storeService.restore();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (outcome == RestoreOutcome.restored) {
        _owned = true;
      }
    });
    switch (outcome) {
      case RestoreOutcome.restored:
        _showMessage('Purchase restored.');
      case RestoreOutcome.nothingToRestore:
        _showMessage('No purchases to restore.');
      case RestoreOutcome.failed:
        _showMessage('Restore failed. Check your connection and try again.');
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
            : LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _packCard(context),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _busy ? null : _restore,
                              child: const Text('Restore'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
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
                onPressed: _busy ? null : _buy,
                child: Text('Buy for ${item.priceString}'),
              )
            else ...[
              const Text('Store is unavailable right now.'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _busy ? null : _load,
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
