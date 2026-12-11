import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../utils/app_strings.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';

enum ProductSort {
  none,
  priceLowToHigh,
  priceHighToLow,
  topRated,
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.apiService});

  final ApiService? apiService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ApiService _apiService;
  late final bool _ownsApiService;

  late Future<List<Product>> _productsFuture;
  String _selectedCategory = '';
  ProductSort _sort = ProductSort.none;

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? ApiService();
    _productsFuture = _apiService.fetchProducts(limit: 30);
  }

  @override
  void dispose() {
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }

  Future<void> _reload() async {
    final Future<List<Product>> future = _apiService.fetchProducts(limit: 30);
    setState(() => _productsFuture = future);
    try {
      await future;
    } catch (_) {
    }
  }

  void _selectCategory(String category) {
    setState(() => _selectedCategory = category);
  }

  Future<void> _openSortSheet() async {
    final ProductSort? selected = await showModalBottomSheet<ProductSort>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  AppStrings.sortTitle,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              for (final ProductSort option in ProductSort.values)
                ListTile(
                  onTap: () => Navigator.of(sheetContext).pop(option),
                  leading: Icon(
                    _sort == option
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: _sort == option
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  title: Text(
                    _sortLabel(option),
                    style: Theme.of(sheetContext).textTheme.bodyLarge,
                  ),
                ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      setState(() => _sort = selected);
    }
  }

  String _sortLabel(ProductSort option) {
    switch (option) {
      case ProductSort.none:
        return AppStrings.sortDefault;
      case ProductSort.priceLowToHigh:
        return AppStrings.sortPriceLowToHigh;
      case ProductSort.priceHighToLow:
        return AppStrings.sortPriceHighToLow;
      case ProductSort.topRated:
        return AppStrings.sortTopRated;
    }
  }

  List<String> _categoriesOf(List<Product> products) {
    final Set<String> categories = <String>{};
    for (final Product product in products) {
      if (product.category.isNotEmpty) {
        categories.add(product.category);
      }
    }
    final List<String> sorted = categories.toList()..sort();
    return <String>['', ...sorted];
  }

  List<Product> _visibleProducts(List<Product> products) {
    final List<Product> result = List<Product>.of(products);
    final List<Product> filtered = _selectedCategory.isEmpty
        ? result
        : result
            .where((Product product) => product.category == _selectedCategory)
            .toList();

    switch (_sort) {
      case ProductSort.none:
        break;
      case ProductSort.priceLowToHigh:
        filtered.sort(
          (Product a, Product b) => a.finalPrice.compareTo(b.finalPrice),
        );
        break;
      case ProductSort.priceHighToLow:
        filtered.sort(
          (Product a, Product b) => b.finalPrice.compareTo(a.finalPrice),
        );
        break;
      case ProductSort.topRated:
        filtered.sort(
          (Product a, Product b) => b.rating.compareTo(a.rating),
        );
        break;
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
      builder: (
        BuildContext context,
        AsyncSnapshot<List<Product>> snapshot,
      ) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingView();
        }

        if (snapshot.hasError) {
          final Object error = snapshot.error!;
          final String message =
              error is ApiException ? error.message : error.toString();
          return ErrorView(message: message, onRetry: _reload);
        }

        final List<Product> products = snapshot.data ?? const <Product>[];
        if (products.isEmpty) {
          return EmptyStateView(
            icon: Icons.inventory_2_outlined,
            title: AppStrings.emptyProductsTitle,
            message: AppStrings.emptyProductsMessage,
            actionLabel: AppStrings.retry,
            onAction: _reload,
          );
        }

        return _buildProductsView(products);
      },
    );
  }

  Widget _buildProductsView(List<Product> products) {
    final List<String> categories = _categoriesOf(products);
    final List<Product> visible = _visibleProducts(products);

    final double screenWidth = MediaQuery.sizeOf(context).width;
    final int crossAxisCount = screenWidth >= 900
        ? 4
        : screenWidth >= 600
            ? 3
            : 2;
    const double horizontalPadding = 16;
    const double spacing = 12;
    final double tileWidth =
        (screenWidth - (horizontalPadding * 2) - (spacing * (crossAxisCount - 1))) /
            crossAxisCount;

    return RefreshIndicator(
      onRefresh: _reload,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          const SliverToBoxAdapter(child: _WelcomeBanner()),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: SectionHeader(title: AppStrings.categoriesTitle),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) {
                  final String category = categories[index];
                  return _CategoryChip(
                    label: category.isEmpty
                        ? AppStrings.allCategories
                        : category,
                    isSelected: _selectedCategory == category,
                    onTap: () => _selectCategory(category),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: SectionHeader(
                title: AppStrings.productsTitle,
                subtitle:
                    '${AppStrings.productsCountPrefix}: ${visible.length}',
                trailing: _SortChip(onTap: _openSortSheet),
              ),
            ),
          ),
          if (visible.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.search_off_rounded,
                title: AppStrings.emptyProductsTitle,
                message: AppStrings.emptyProductsMessage,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: horizontalPadding,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                  mainAxisExtent: tileWidth + 104,
                ),
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int index) {
                    return ProductCard(product: visible[index]);
                  },
                  childCount: visible.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: <Color>[AppColors.primary, AppColors.primaryDark],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
      ),
      child: Stack(
        children: <Widget>[
          const PositionedDirectional(
            top: -34,
            end: -20,
            child: _BannerCircle(size: 110, color: Color(0x1FFFFFFF)),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text(
                      AppStrings.homeGreeting,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.homeSubtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withAlpha(222),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(41),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.local_mall_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BannerCircle extends StatelessWidget {
  const _BannerCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.swap_vert_rounded,
              size: 16,
              color: AppColors.primary,
            ),
            SizedBox(width: 4),
            Text(
              AppStrings.sortTooltip,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
