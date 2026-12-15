import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/capsule_provider.dart';
import '../providers/catalog_provider.dart';
import '../widgets/capsule_badge_button.dart';
import '../widgets/state_views.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  final Product? initialProduct;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.initialProduct,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _noteController = TextEditingController();

  Product? _product;
  bool _isLoading = false;
  String? _error;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialProduct != null) {
      _product = widget.initialProduct;
      _prefillNote(widget.initialProduct!.id);
    } else {
      _loadProductById();
    }
  }

  void _prefillNote(int productId) {
    final existing = context.read<CapsuleProvider>().findItem(productId);
    if (existing != null && existing.note.isNotEmpty) {
      _noteController.text = existing.note;
    }
  }

  Future<void> _loadProductById() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fetched = await context.read<CatalogProvider>().getProductById(
        widget.productId,
      );
      if (!mounted) return;
      _prefillNote(fetched.id);
      setState(() {
        _product = fetched;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final capsule = context.watch<CapsuleProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Piece Details'),
        actions: [
          if (_product != null)
            IconButton(
              tooltip: 'Copy Deep Link',
              onPressed: () {
                final link = 'narxoz://store/product/${_product!.id}';
                Clipboard.setData(ClipboardData(text: link));
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('Deep link copied: $link'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              },
              icon: const Icon(Icons.share_outlined),
            ),
          const CapsuleBadgeButton(),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildContent(context, theme, capsule),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ThemeData theme,
    CapsuleProvider capsule,
  ) {
    if (_isLoading) {
      return const CatalogLoadingView();
    }
    if (_error != null || _product == null) {
      return CatalogErrorView(
        message: _error ?? 'Piece not found.',
        onRetry: _loadProductById,
      );
    }

    final product = _product!;
    final isInCapsule = capsule.isInCapsule(product.id);
    final images = product.images;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'product-hero-${product.id}',
            child: Container(
              height: 280,
              width: double.infinity,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.45,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: PageView.builder(
                controller: _pageController,
                itemCount: images.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Image.network(
                      images[index],
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.checkroom_outlined,
                        size: 64,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (images.length > 1) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(images.length, (index) {
                final active = index == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 7,
                  width: active ? 20 : 7,
                  decoration: BoxDecoration(
                    color: active
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  product.brand.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.star_rounded,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 4),
              Text(
                '${product.rating.toStringAsFixed(1)} / 5.0',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            product.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            product.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.45,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Stylist Capsule Note (Saved Offline)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: 'e.g. Pair with beige trench coat & gold hoops...',
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                context.read<CapsuleProvider>().addOrUpdatePiece(
                  product,
                  note: _noteController.text.trim(),
                );
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        isInCapsule
                            ? 'Updated piece & note in My Capsule'
                            : 'Added to My Capsule',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              },
              icon: Icon(
                isInCapsule
                    ? Icons.check_circle_outline_rounded
                    : Icons.shopping_bag_outlined,
              ),
              label: Text(
                isInCapsule
                    ? 'Add +1 & Save Styling Note'
                    : 'Add to My Capsule',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
