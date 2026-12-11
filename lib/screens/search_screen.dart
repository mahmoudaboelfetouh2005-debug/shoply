import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_colors.dart';
import '../utils/app_strings.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/product_list_tile.dart';
import '../widgets/store_app_bar.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();
  final ApiService _apiService = ApiService();

  Future<List<Product>>? _resultsFuture;
  String _lastQuery = '';

  static const List<String> _suggestions = <String>[
    'phone',
    'laptop',
    'watch',
    'fragrance',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  String? _validateQuery(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return AppStrings.searchValidationEmpty;
    }
    if (text.length < 2) {
      return AppStrings.searchValidationShort;
    }
    if (!RegExp(r'[A-Za-z\u0600-\u06FF]').hasMatch(text)) {
      return AppStrings.searchValidationLetters;
    }
    return null;
  }

  void _runSearch(String query) {
    final String trimmed = query.trim();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _lastQuery = trimmed;
      _resultsFuture = _apiService.searchProducts(trimmed);
    });
  }

  void _useSuggestion(String suggestion) {
    _searchController.text = suggestion;
    _runSearch(suggestion);
  }

  Widget _buildResults() {
    final Future<List<Product>>? future = _resultsFuture;

    if (future == null) {
      return const EmptyStateView(
        icon: Icons.manage_search_rounded,
        title: AppStrings.searchIdleTitle,
        message: AppStrings.searchIdleMessage,
      );
    }

    return FutureBuilder<List<Product>>(
      future: future,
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
          return ErrorView(
            message: message,
            onRetry: () => _runSearch(_lastQuery),
          );
        }

        final List<Product> products = snapshot.data ?? const <Product>[];
        if (products.isEmpty) {
          return const EmptyStateView(
            icon: Icons.search_off_rounded,
            title: AppStrings.searchEmptyTitle,
            message: AppStrings.searchEmptyMessage,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                '${AppStrings.searchResultsPrefix} "$_lastQuery" '
                '(${products.length})',
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: products.length,
                itemBuilder: (BuildContext context, int index) {
                  return ProductListTile(product: products[index]);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const StoreAppBar(title: AppStrings.searchTitle),
      body: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextFormField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    onFieldSubmitted: _runSearch,
                    validator: _validateQuery,
                    decoration: AppTheme.inputDecoration(
                      label: AppStrings.searchTitle,
                      hint: AppStrings.searchHint,
                      icon: Icons.search_rounded,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          AppStrings.searchHelper,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () => _runSearch(_searchController.text),
                        icon: const Icon(Icons.search_rounded, size: 19),
                        label: const Text(AppStrings.searchButton),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 46,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _suggestions.length,
                      separatorBuilder:
                          (BuildContext context, int index) =>
                              const SizedBox(width: 8),
                      itemBuilder: (BuildContext context, int index) {
                        final String suggestion = _suggestions[index];
                        return ActionChip(
                          onPressed: () => _useSuggestion(suggestion),
                          backgroundColor: AppColors.background,
                          side: const BorderSide(color: AppColors.divider),
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          label: Text(
                            suggestion,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }
}
