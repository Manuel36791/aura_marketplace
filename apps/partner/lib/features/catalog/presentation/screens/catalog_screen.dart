import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:partner/features/catalog/domain/failures/catalog_failure.dart';
import 'package:partner/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:partner/features/catalog/presentation/widgets/add_product_sheet.dart';
import 'package:partner/features/catalog/presentation/widgets/product_inventory_card.dart';
import 'package:partner/flavors.dart';

class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  String _filterLabel(CatalogFilter filter) {
    switch (filter) {
      case CatalogFilter.all:
        return 'All';
      case CatalogFilter.lowStock:
        return 'Low Stock';
      case CatalogFilter.outOfStock:
        return 'Out of Stock';
      case CatalogFilter.inactive:
        return 'Inactive';
    }
  }

  Future<void> _runWithErrorSnackBar(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on CatalogFailure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update catalog')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(filteredCatalogProvider);
    final summary = ref.watch(catalogSummaryProvider);
    final selectedFilter = ref.watch(catalogFilterProvider);

    return Scaffold(
      appBar: AppBar(title: Text(F.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(label: Text('Total ${summary.totalCount}')),
                Chip(label: Text('Low ${summary.lowStockCount}')),
                Chip(label: Text('Out ${summary.outOfStockCount}')),
                Chip(label: Text('Inactive ${summary.inactiveCount}')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: TextField(
              key: const Key('catalog_search_input'),
              decoration: const InputDecoration(
                hintText: 'Search by product name or SKU',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) =>
                  ref.read(catalogSearchQueryProvider.notifier).setQuery(v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: CatalogFilter.values.map((f) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    key: Key('filter_${f.name}'),
                    label: Text(_filterLabel(f)),
                    selected: selectedFilter == f,
                    onSelected: (_) =>
                        ref.read(catalogFilterProvider.notifier).setFilter(f),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(catalogNotifierProvider.notifier).refresh(),
              child: filtered.when(
                data: (products) {
                  if (products.isEmpty) {
                    return ListView(
                      children: const [
                        SizedBox(height: 80),
                        Center(child: Text('No products match your filter')),
                      ],
                    );
                  }
                  return ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, i) {
                      final p = products[i];
                      return ProductInventoryCard(
                        product: p,
                        onDecrement: () => _runWithErrorSnackBar(
                          context,
                          () => ref
                              .read(catalogNotifierProvider.notifier)
                              .updateStock(
                                productId: p.id,
                                stockQuantity: p.stockQuantity - 1,
                              ),
                        ),
                        onIncrement: () => _runWithErrorSnackBar(
                          context,
                          () => ref
                              .read(catalogNotifierProvider.notifier)
                              .updateStock(
                                productId: p.id,
                                stockQuantity: p.stockQuantity + 1,
                              ),
                        ),
                        onToggleActive: (v) => _runWithErrorSnackBar(
                          context,
                          () => ref
                              .read(catalogNotifierProvider.notifier)
                              .toggleAvailability(productId: p.id, isActive: v),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => ListView(
                  children: [
                    const SizedBox(height: 80),
                    Center(
                      child: Column(
                        children: [
                          Text('Error loading catalog: $e'),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => ref
                                .read(catalogNotifierProvider.notifier)
                                .refresh(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('catalog_add_fab'),
        onPressed: () {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => AddProductSheet(
              onSubmit: (data) async {
                await ref
                    .read(catalogNotifierProvider.notifier)
                    .createProduct(
                      name: data['name'] as String,
                      sku: data['sku'] as String,
                      category: data['category'] as String,
                      price: data['price'] as double,
                      stockQuantity: data['stockQuantity'] as int,
                      description: data['description'] as String?,
                    );
              },
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
