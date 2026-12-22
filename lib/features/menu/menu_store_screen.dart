import 'package:flutter/material.dart';

import '../../services/entitlement_service.dart';
import '../../services/purchase_reconcile.dart';
import '../../services/store_service.dart';
import 'menu_disc_button.dart';

/// The Store inside the Menu (contract MENU-1
/// §2.6): a NEW screen beside the S3-02
/// StoreScreen, which stays the folio tiles'
/// destination (§0.4(h)). Five pack rows: Level 1
/// is the live pack — its price is the store's
/// own `priceString`, never hardcoded (§2.6.2) —
/// and Levels 2–5 are static "Coming Soon" cards
/// with no price and no button. Restore
/// Purchases stands here too (Q7, §2.6.3), and
/// ownership reads the shell's one
/// EntitlementService, so every surface agrees
/// (§2.6.4).
///
/// Buy and Restore run the shell's shared store
/// service and answer with the SA-SR message set
/// of the S3-02 screen (§2.6.3), under one busy
/// flag: while either is in flight, both stand
/// disabled (§2.6.3, MENU-T1-24).
class MenuStoreScreen extends StatefulWidget {
  const MenuStoreScreen({
    super.key,
    required this.storeService,
    required this.entitlementService,
    required this.productId,
    required this.entitlementId,
  });

  final StoreService storeService;
  final EntitlementService entitlementService;
  final String productId;
  final String entitlementId;

  @override
  State<MenuStoreScreen> createState() => _MenuStoreScreenState();
}

class _MenuStoreScreenState extends State<MenuStoreScreen> {
  bool _loading = true;
  bool _owned = false;
  StoreItem? _item;

  /// One busy flag for both operations (§2.6.3):
  /// while a purchase or a restore is in flight,
  /// the Buy button and the Restore button both
  /// stand disabled.
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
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

  void _showMessage(String message) {
    setState(() => _message = message);
  }

  /// The Buy road (§2.6.3): the SA-SR messages of
  /// the S3-02 screen, word for word — purchased
  /// and failed and pending speak, cancelled
  /// stays silent. A landed purchase marks the
  /// pack owned on this screen at once (the
  /// outcome itself certifies the entitlement is
  /// active, SA-ST-1), so Level 1 reads Owned
  /// without waiting for a reload. A failed
  /// purchase is reconciled against the
  /// entitlement first, through the same shared
  /// road the S3-02 screen uses
  /// (purchase_reconcile.dart): Play may have
  /// taken the payment while the SDK call failed
  /// (audit 22/12/2026; Fable 7961809459 item 1).
  Future<void> _buy() async {
    if (_busy) return;
    setState(() => _busy = true);
    final outcome = await widget.storeService.purchase(widget.productId);
    if (!mounted) return;
    final owned = await purchaseOutcomeOwned(
      outcome: outcome,
      entitlementService: widget.entitlementService,
      entitlementId: widget.entitlementId,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (owned) setState(() => _owned = true);
    final message = purchaseOutcomeMessage(outcome, owned: owned);
    if (message != null) _showMessage(message);
  }

  /// The Restore road (§2.6.3): the same SA-SR
  /// message set; a landed restore marks the
  /// pack owned like a purchase does.
  Future<void> _restore() async {
    if (_busy) return;
    setState(() => _busy = true);
    final outcome = await widget.storeService.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case RestoreOutcome.restored:
        _showMessage('Purchase restored.');
        setState(() => _owned = true);
      case RestoreOutcome.nothingToRestore:
        _showMessage('No purchases to restore.');
      case RestoreOutcome.failed:
        _showMessage('Restore failed. Check your connection and try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DiscAppBar(
        appBar: AppBar(
          leading: MenuDiscButton(
            icon: Icons.chevron_left,
            semanticsLabel: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: const Text('Store'),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('One purchase per pack — yours to keep. No ads.'),
                    const SizedBox(height: 16),
                    for (var level = 1; level <= 5; level++)
                      _packRow(context, level),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy ? null : _restore,
                      child: const Text('Restore'),
                    ),
                    // The SA-SR result line (§2.6.3):
                    // it stands in the body under
                    // the actions it reports on — a
                    // SnackBar would cover the
                    // Restore button at short
                    // heights and queue behind the
                    // previous result. It takes no
                    // space until the first result
                    // lands, so the settled layout
                    // (and its goldens) is unchanged.
                    if (_message != null) ...[
                      const SizedBox(height: 8),
                      Text(_message!),
                    ],
                    const SizedBox(height: 8),
                    const Text('Prices are shown by the store on your device.'),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _packRow(BuildContext context, int level) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Level $level',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Text('125 prints · all 5 themes'),
                ],
              ),
            ),
            _packAction(level),
          ],
        ),
      ),
    );
  }

  Widget _packAction(int level) {
    if (level > 1) {
      // §2.6.2: a static label — no button, no
      // price in any form.
      return const Text('Coming Soon');
    }
    if (_owned) return const Text('Owned');
    final item = _item;
    if (item == null) {
      return const Text('Store is unavailable right now.');
    }
    return ElevatedButton(
      onPressed: _busy ? null : _buy,
      child: Text('Buy for ${item.priceString}'),
    );
  }
}
