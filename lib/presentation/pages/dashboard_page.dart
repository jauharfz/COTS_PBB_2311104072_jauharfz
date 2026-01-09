import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system/colors.dart';
import '../../design_system/typography.dart';
import '../../design_system/spacing.dart';
import '../../controllers/recipe_controller.dart';
import '../widgets/recipe_card.dart';
import '../widgets/custom_button.dart';
import 'recipe_list_page.dart';
import 'recipe_detail_page.dart';
import 'add_recipe_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeController>().loadRecipes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Resep Masakan', style: AppTypography.title),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RecipeListPage()),
              );
            },
            child: Text(
              'Daftar Resep',
              style: AppTypography.body.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
      body: Consumer<RecipeController>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${provider.error}',
                    style: AppTypography.body.copyWith(color: AppColors.danger),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomButton(
                    text: 'Retry',
                    onPressed: () => provider.loadRecipes(),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total Resep',
                        '${provider.totalRecipesCount}',
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _buildStatCard(
                        'Sarapan',
                        '${provider.getRecipeCountByCategory('Sarapan')}',
                        AppColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Makan Siang &\nMalam',
                        '${provider.getRecipeCountByCategory('Makan Siang') + provider.getRecipeCountByCategory('Makan Malam')}',
                        AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _buildStatCard(
                        'Dessert',
                        '${provider.getRecipeCountByCategory('Dessert')}',
                        AppColors.danger,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xl),

                // Latest Recipes Section
                Text('Resep Terbaru', style: AppTypography.section),
                const SizedBox(height: AppSpacing.md),

                if (provider.latestRecipes.isEmpty)
                  Center(
                    child: Column(
                      children: [
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          'Belum ada resep',
                          style: AppTypography.body.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        CustomButton(
                          text: 'Tambah Resep Pertama',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AddRecipePage(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  )
                else
                  ...provider.latestRecipes.map(
                    (recipe) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: RecipeCard(
                        recipe: recipe,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  RecipeDetailPage(recipe: recipe),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                const SizedBox(height: AppSpacing.xl),

                // Add Recipe Button
                SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    text: 'Tambah Resep Baru',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddRecipePage(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String count, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.xs),
          Text(
            count,
            style: AppTypography.title.copyWith(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
