import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../providers/api_providers.dart';
import '../widgets/meal_card.dart';
import '../widgets/error_retry.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(searchQueryProvider);
    _controller = TextEditingController(text: initialQuery);
    _focus = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    ref.read(searchQueryProvider.notifier).state = value;
  }

  void _clearSearch() {
    _controller.clear();
    ref.read(searchQueryProvider.notifier).state = '';
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final resultsAsync = ref.watch(searchResultsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: TextField(
          controller: _controller,
          focusNode: _focus,
          onChanged: _onChanged,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Search recipes…',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            fillColor: Colors.transparent,
            filled: false,
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded,
                        color: AppTheme.textMuted),
                    onPressed: _clearSearch,
                  )
                : null,
          ),
        ),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _buildBody(query, resultsAsync),
        ),
      ),
    );
  }

  Widget _buildBody(
    String query,
    AsyncValue resultsAsync,
  ) {
    if (query.trim().isEmpty) {
      return const _EmptySearchPrompt();
    }

    return resultsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      ),
      error: (e, _) => ErrorRetry(
        onRetry: () => ref.invalidate(searchResultsProvider),
      ),
      data: (meals) {
        if (meals.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🔍', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text(
                  'No recipes found for\n"$query"',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppTheme.textMuted, fontSize: 15),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                '${meals.length} result${meals.length == 1 ? '' : 's'} for "$query"',
                style: const TextStyle(
                    color: AppTheme.textMuted, fontSize: 13),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: meals.length,
                itemBuilder: (_, i) => MealCard(meal: meals[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptySearchPrompt extends StatelessWidget {
  const _EmptySearchPrompt();

  static const _suggestions = [
    'Chicken', 'Pasta', 'Soup', 'Salad',
    'Beef', 'Salmon', 'Tacos', 'Curry',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🍴 Try searching for…',
              style: TextStyle(
                  fontSize: 15, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _suggestions
                  .map(
                    (s) => ActionChip(
                      label: Text(s),
                      onPressed: () {
                        ref.read(searchQueryProvider.notifier).state = s;
                      },
                      backgroundColor: AppTheme.surface,
                      side: const BorderSide(color: AppTheme.primaryLight),
                      labelStyle: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w500),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
