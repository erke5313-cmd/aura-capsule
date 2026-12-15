import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../widgets/capsule_badge_button.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

class _CategoryOption {
  final String id;
  final String label;
  const _CategoryOption(this.id, this.label);
}

const _capsuleCategories = [
  _CategoryOption('all', 'All Pieces'),
  _CategoryOption('womens-bags', 'Bags'),
  _CategoryOption('womens-jewellery', 'Jewellery'),
  _CategoryOption('sunglasses', 'Sunglasses'),
  _CategoryOption('womens-dresses', 'Dresses'),
  _CategoryOption('womens-shoes', 'Shoes'),
];

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = context.watch<CatalogProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AURA CAPSULE',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
              ),
            ),
            Text(
              'Curated Wardrobe & Lookbook',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Stylist Profile & Settings',
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.person_outline_rounded),
          ),
          const CapsuleBadgeButton(),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {});
                context.read<CatalogProvider>().onSearchChanged(value);
              },
              decoration: InputDecoration(
                hintText: 'Search bags, jewellery, brands...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                          context.read<CatalogProvider>().clearSearch();
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _capsuleCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _capsuleCategories[index];
                final isSelected = catalog.selectedCategory == category.id;

                return ChoiceChip(
                  label: Text(category.label),
                  selected: isSelected,
                  onSelected: (_) {
                    context.read<CatalogProvider>().selectCategory(category.id);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _buildBody(context, catalog)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, CatalogProvider catalog) {
    switch (catalog.status) {
      case CatalogStatus.loading:
        return const CatalogLoadingView();

      case CatalogStatus.error:
        return CatalogErrorView(
          message: catalog.errorMessage,
          onRetry: () => context.read<CatalogProvider>().loadCatalog(),
        );

      case CatalogStatus.success:
        final products = catalog.filteredProducts;
        if (products.isEmpty) {
          return EmptyFilterView(
            onReset: () {
              _searchController.clear();
              setState(() {});
              final provider = context.read<CatalogProvider>();
              provider.clearSearch();
              provider.selectCategory('all');
            },
          );
        }

        return RefreshIndicator(
          onRefresh: () => context.read<CatalogProvider>().loadCatalog(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 700 ? 3 : 2;
              return GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.68,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ProductCard(
                    product: product,
                    onTap: () =>
                        context.push('/product/${product.id}', extra: product),
                  );
                },
              );
            },
          ),
        );
    }
  }
}
