import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:partner/features/catalog/domain/entities/product.dart';

class ProductInventoryCard extends StatelessWidget {
  const ProductInventoryCard({
    super.key,
    required this.product,
    this.onDecrement,
    this.onIncrement,
    this.onToggleActive,
  });

  final Product product;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final ValueChanged<bool>? onToggleActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (badge, badgeColor) = _statusBadge();

    return Card(
      key: Key('product_card_${product.id}'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${product.sku} · ${product.category}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (product.description != null &&
                product.description!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                product.description!,
                style: theme.textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AuraColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  key: Key('decrement_stock_${product.id}'),
                  onPressed: product.stockQuantity > 0 ? onDecrement : null,
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: 'Decrease stock',
                ),
                Text(
                  '${product.stockQuantity}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  key: Key('increment_stock_${product.id}'),
                  onPressed: onIncrement,
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Increase stock',
                ),
                const SizedBox(width: 4),
                Switch(
                  key: Key('toggle_active_${product.id}'),
                  value: product.isActive,
                  onChanged: onToggleActive,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  (String, Color) _statusBadge() {
    if (!product.isActive) {
      return ('Inactive', Colors.grey);
    }
    if (product.isOutOfStock) {
      return ('Out of Stock', Colors.red);
    }
    if (product.isLowStock) {
      return ('Low Stock', AuraColors.primary);
    }
    return ('In Stock', Colors.green);
  }
}
