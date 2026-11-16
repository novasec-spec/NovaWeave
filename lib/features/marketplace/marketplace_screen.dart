import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../profile/profile_store.dart';
import 'marketplace_store.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  ListingType? _filter;

  static const _crops = [
    'Tomato',
    'Potato',
    'Maize',
    'Cassava',
    'Rice',
    'Wheat',
    'Bean',
    'Mango',
    'Groundnut',
  ];

  Future<void> _postListing() async {
    final profile = context.read<ProfileStore>();
    final store = context.read<MarketplaceStore>();
    var type = ListingType.selling;
    var crop = _crops.first;
    final qtyCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final locCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Post a listing'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SegmentedButton<ListingType>(
                    segments: const [
                      ButtonSegment(
                        value: ListingType.selling,
                        label: Text('Selling'),
                      ),
                      ButtonSegment(
                        value: ListingType.buying,
                        label: Text('Buying'),
                      ),
                    ],
                    selected: {type},
                    onSelectionChanged: (s) => setDialog(() => type = s.first),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: crop,
                    decoration: const InputDecoration(labelText: 'Crop'),
                    items: [
                      for (final c in _crops)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (c) => setDialog(() => crop = c ?? crop),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: qtyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Quantity (kg)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Price per kg',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: locCtrl,
                    decoration: const InputDecoration(labelText: 'Location'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );

    final qty = parseDecimal(qtyCtrl.text);
    final price = parseDecimal(priceCtrl.text);
    final location = locCtrl.text.trim();
    qtyCtrl.dispose();
    priceCtrl.dispose();
    locCtrl.dispose();

    if (ok != true || !mounted) return;
    if (qty == null ||
        qty <= 0 ||
        price == null ||
        price < 0 ||
        location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a quantity, price and location.'),
        ),
      );
      return;
    }
    await store.addListing(
      type: type,
      crop: crop,
      quantityKg: qty,
      pricePerKg: price,
      location: location,
      postedBy: profile.displayName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<MarketplaceStore>();
    final theme = Theme.of(context);
    final listings = store.filtered(_filter);
    final averages = store.averagePriceByCrop.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Scaffold(
      appBar: AppBar(title: const Text('Agricultural Marketplace')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _postListing,
        icon: const Icon(Icons.add),
        label: const Text('Post listing'),
      ),
      body: PageList(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          SegmentedButton<ListingType?>(
            segments: const [
              ButtonSegment(value: null, label: Text('All')),
              ButtonSegment(value: ListingType.selling, label: Text('Selling')),
              ButtonSegment(value: ListingType.buying, label: Text('Buying')),
            ],
            selected: {_filter},
            onSelectionChanged: (s) => setState(() => _filter = s.first),
          ),
          SectionCard(
            title: 'Price insights (avg per kg)',
            icon: Icons.trending_up,
            child: averages.isEmpty
                ? const Text('No prices yet.')
                : SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(drawVerticalLine: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 36,
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                final i = value.toInt();
                                if (i < 0 || i >= averages.length) {
                                  return const SizedBox.shrink();
                                }
                                final name = averages[i].key;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: RotatedBox(
                                    quarterTurns: 0,
                                    child: Text(
                                      name.length > 7
                                          ? '${name.substring(0, 6)}…'
                                          : name,
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: [
                          for (var i = 0; i < averages.length; i++)
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: averages[i].value,
                                  width: 18,
                                  borderRadius: BorderRadius.circular(4),
                                  color: theme.colorScheme.primary,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
          ),
          if (listings.isEmpty)
            const EmptyState(
              icon: Icons.storefront_outlined,
              message: 'No listings yet. Post what you are selling or buying.',
            ),
          for (final l in listings)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                leading: CircleAvatar(
                  backgroundColor: l.type == ListingType.selling
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.tertiaryContainer,
                  child: Icon(
                    l.type == ListingType.selling
                        ? Icons.sell_outlined
                        : Icons.shopping_basket_outlined,
                  ),
                ),
                title: Text(
                  '${l.crop} · ${l.quantityKg.toStringAsFixed(0)} kg',
                ),
                subtitle: Text(
                  '${l.type == ListingType.selling ? 'Selling' : 'Buying'} at '
                  '${l.pricePerKg.toStringAsFixed(2)}/kg · ${l.location}'
                  '${l.isSample ? ' · sample' : ''}',
                ),
                trailing: l.isSample
                    ? null
                    : IconButton(
                        tooltip: 'Remove listing',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => store.removeListing(l.id),
                      ),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Buyer–seller messaging is on the NovaWeave roadmap.',
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
