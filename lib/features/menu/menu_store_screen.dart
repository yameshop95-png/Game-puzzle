import 'package:flutter/material.dart';

import '../../services/entitlement_service.dart';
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
/// STUB for the MENU-1 test PR (contract §7.2):
/// the frame — the rows load and render the
/// pinned strings (§2.11) — while Buy and Restore
/// are inert. The purchase/restore behaviour and
/// the shell wiring land with the feat PR, so
/// the outcome cases are red by design on this
/// branch.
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

  /// STUB: the purchase lands with the feat PR.
  void _buyStub() {}

  /// STUB: the restore lands with the feat PR.
  void _restoreStub() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: MenuDiscButton(
          icon: Icons.chevron_left,
          semanticsLabel: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Store'),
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
                      onPressed: _restoreStub,
                      child: const Text('Restore'),
                    ),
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
      onPressed: _buyStub,
      child: Text('Buy for ${item.priceString}'),
    );
  }
}
