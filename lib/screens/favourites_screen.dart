import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/meal.dart';
import '../providers/favourites_provider.dart';
import '../widgets/error_retry.dart';
import 'recipe_detail_screen.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favMealsAsync = ref.watch(favouriteMealsProvider);
    final favIds = ref.watch(favouritesProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                child: Text(
                  'Favourites',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
              ),
            ),
            if (favIds.isEmpty)
              const SliverFillRemaining(child: _EmptyFavourites())
            else
              favMealsAsync.when(
                loading: () => const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppTheme.primary),
                  ),
                ),
                error: (e, _) => SliverFillRemaining(
                  child: ErrorRetry(
                    message: 'Could not load favourites',
                    onRetry: () => ref.invalidate(favouriteMealsProvider),
                  ),
                ),
                data: (meals) => SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _FavouriteListTile(meal: meals[i]),
                      childCount: meals.length,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FavouriteListTile extends ConsumerWidget {
  const _FavouriteListTile({required this.meal});
  final Meal meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RecipeDetailScreen(mealId: meal.id),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: AppTheme.cardShadow,
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.hardEdge,
          child: Row(
            children: [
              // Thumbnail
              CachedNetworkImage(
                imageUrl: meal.thumbnail,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  width: 90,
                  height: 90,
                  color: AppTheme.background,
                  child: const Icon(Icons.restaurant,
                      color: AppTheme.textMuted),
                ),
              ),
              // Info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.place_outlined,
                              size: 13, color: AppTheme.textMuted),
                          const SizedBox(width: 4),
                          Text(
                            '${meal.area} · ${meal.category}',
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Remove button
              IconButton(
                icon: const Icon(Icons.favorite_rounded,
                    color: AppTheme.primary),
                onPressed: () =>
                    ref.read(favouritesProvider.notifier).toggle(meal.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFavourites extends StatelessWidget {
  const _EmptyFavourites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('💛', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            'No favourites yet',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the ♡ on any recipe to\nsave it here for later.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
