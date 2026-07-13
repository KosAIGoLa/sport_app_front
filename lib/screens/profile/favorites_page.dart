import 'package:flutter/material.dart';
import '../../core/app_strings.dart';
import '../../data/user_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/live_stream_card.dart';
import '../../widgets/profile_scaffold.dart';
import '../live_detail_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final list = userStore.favorites;
        return ProfileScaffold(
          title: AppStrings.myFavoritesTitle(list.length),
          body: list.isEmpty
              ? const EmptyState(
                  icon: Icons.favorite_border,
                  message: AppStrings.noFavoritesYet,
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final stream = list[index];
                    return Stack(
                      children: [
                        LiveStreamCard(
                          stream: stream,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LiveDetailPage(stream: stream),
                              ),
                            );
                          },
                        ),
                        Positioned(
                          top: 6,
                          right: 6,
                          child: GestureDetector(
                            onTap: () {
                              userStore.removeFavorite(stream);
                              showAppSnack(context, AppStrings.favoriteRemoved);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.favorite,
                                color: AppColors.hotPink,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
        );
      },
    );
  }
}
