import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/meal.dart';
import '../providers/api_providers.dart';
import '../providers/favourites_provider.dart';
import '../widgets/error_retry.dart';

class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({super.key, required this.mealId});

  final String mealId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealAsync = ref.watch(mealDetailProvider(mealId));

    return Scaffold(
      body: mealAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
        error: (e, _) => ErrorRetry(
          message: 'Could not load recipe',
          onRetry: () => ref.invalidate(mealDetailProvider(mealId)),
        ),
        data: (meal) {
          if (meal == null) {
            return const Center(child: Text('Recipe not found'));
          }
          return _MealBody(meal: meal);
        },
      ),
    );
  }
}

class _MealBody extends ConsumerStatefulWidget {
  const _MealBody({required this.meal});
  final Meal meal;

  @override
  ConsumerState<_MealBody> createState() => _MealBodyState();
}

class _MealBodyState extends ConsumerState<_MealBody>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal;
    final isFav = ref.watch(
      favouritesProvider.select((ids) => ids.contains(meal.id)),
    );

    return CustomScrollView(
      slivers: [
        // ── Hero image + app bar ──────────────────────────────────
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: AppTheme.surface,
          leading: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: AppTheme.textDark),
            ),
          ),
          actions: [
            GestureDetector(
              onTap: () =>
                  ref.read(favouritesProvider.notifier).toggle(meal.id),
              child: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? AppTheme.primary : AppTheme.textMuted,
                ),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: CachedNetworkImage(
              imageUrl: meal.thumbnail,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                color: AppTheme.background,
                child: const Icon(Icons.restaurant,
                    size: 64, color: AppTheme.textMuted),
              ),
            ),
          ),
        ),

        // ── Meal info ─────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tags
                Row(
                  children: [
                    _Badge(meal.category,
                        bg: AppTheme.secondary, fg: AppTheme.textDark),
                    const SizedBox(width: 8),
                    _Badge(meal.area,
                        bg: AppTheme.primaryLight, fg: Colors.white),
                    ...meal.tagList.take(2).map(
                          (t) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: _Badge(t,
                                bg: AppTheme.background,
                                fg: AppTheme.textMuted),
                          ),
                        ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(meal.name,
                    style: Theme.of(context).textTheme.displayLarge!
                        .copyWith(fontSize: 26)),
                const SizedBox(height: 20),
                // ── Tabs ────────────────────────────────────────────
                TabBar(
                  controller: _tabController,
                  labelColor: AppTheme.primary,
                  unselectedLabelColor: AppTheme.textMuted,
                  indicatorColor: AppTheme.primary,
                  indicatorSize: TabBarIndicatorSize.label,
                  tabs: const [
                    Tab(text: 'Ingredients'),
                    Tab(text: 'Instructions'),
                  ],
                ),
              ],
            ),
          ),
        ),

        // ── Tab views ─────────────────────────────────────────────
        SliverFillRemaining(
          child: TabBarView(
            controller: _tabController,
            children: [
              _IngredientsTab(meal: meal),
              _InstructionsTab(meal: meal),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Ingredients tab ────────────────────────────────────────────────────────

class _IngredientsTab extends StatelessWidget {
  const _IngredientsTab({required this.meal});
  final Meal meal;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      itemCount: meal.ingredientMeasures.length,
      separatorBuilder: (_, __) =>
          const Divider(color: AppTheme.background, height: 1),
      itemBuilder: (_, i) {
        final item = meal.ingredientMeasures[i];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: item.thumbnailUrl,
              width: 44,
              height: 44,
              fit: BoxFit.contain,
              errorWidget: (_, __, ___) => Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.eco_rounded,
                    color: AppTheme.textMuted, size: 20),
              ),
            ),
          ),
          title: Text(
            item.ingredient,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          trailing: Text(
            item.measure,
            style: const TextStyle(
              color: AppTheme.primary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        );
      },
    );
  }
}

// ── Instructions tab ───────────────────────────────────────────────────────

class _InstructionsTab extends StatelessWidget {
  const _InstructionsTab({required this.meal});
  final Meal meal;

  @override
  Widget build(BuildContext context) {
    // Split instructions into numbered steps
    final steps = meal.instructions
        .split(RegExp(r'\r?\n+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        ...steps.asMap().entries.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  margin: const EdgeInsets.only(top: 2, right: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${e.key + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    e.value.trim(),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (meal.youtubeVideoId != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              // In production integrate url_launcher here
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('YouTube: ${meal.youtubeUrl}'),
                  backgroundColor: AppTheme.primary,
                ),
              );
            },
            icon: const Icon(Icons.play_circle_outline_rounded),
            label: const Text('Watch on YouTube'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: const BorderSide(color: AppTheme.primary),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
      ],
    );
  }
}

// ── Badge widget ───────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  const _Badge(this.label, {required this.bg, required this.fg});
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
