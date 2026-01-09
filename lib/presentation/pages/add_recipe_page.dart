import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system/colors.dart';
import '../../design_system/typography.dart';
import '../../design_system/spacing.dart';
import '../../models/recipe.dart';
import '../../controllers/recipe_controller.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_input.dart';
import '../widgets/category_dropdown.dart';

class AddRecipePage extends StatefulWidget {
  const AddRecipePage({Key? key}) : super(key: key);

  @override
  State<AddRecipePage> createState() => _AddRecipePageState();
}

class _AddRecipePageState extends State<AddRecipePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tambah Resep', style: AppTypography.title),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Input
              CustomInput(
                label: 'Judul Resep',
                controller: _titleController,
                hintText: 'Judul Resep',
                isRequired: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Judul resep wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // Category Dropdown
              CategoryDropdown(
                label: 'Kategori',
                value: _selectedCategory,
                isRequired: true,
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // Ingredients Input
              CustomInput(
                label: 'Bahan-bahan',
                controller: _ingredientsController,
                hintText: 'Masukkan bahan, pisahkan dengan koma (,)',
                maxLines: 4,
                isRequired: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Bahan-bahan wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // Steps Input
              CustomInput(
                label: 'Langkah-langkah',
                controller: _stepsController,
                hintText: 'Masukkan langkah, pisahkan dengan titik (.)',
                maxLines: 6,
                isRequired: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Langkah-langkah wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // Notes Input
              CustomInput(
                label: 'Catatan',
                controller: _noteController,
                hintText: 'Catatan tambahan (opsional)',
                maxLines: 3,
              ),

              const SizedBox(height: AppSpacing.xl),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Batal',
                      type: ButtonType.secondary,
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Consumer<RecipeController>(
                      builder: (context, provider, child) {
                        return CustomButton(
                          text: 'Simpan',
                          isLoading: provider.isLoading,
                          onPressed: () async {
                            if (_formKey.currentState!.validate() &&
                                _selectedCategory != null) {
                              final recipe = Recipe(
                                title: _titleController.text.trim(),
                                category: _selectedCategory!,
                                ingredients: _ingredientsController.text.trim(),
                                steps: _stepsController.text.trim(),
                                note: _noteController.text.trim().isNotEmpty
                                    ? _noteController.text.trim()
                                    : null,
                              );

                              final success = await provider.addRecipe(recipe);

                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Resep berhasil ditambahkan'),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                                Navigator.pop(context);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error: ${provider.error}'),
                                    backgroundColor: AppColors.danger,
                                  ),
                                );
                              }
                            } else if (_selectedCategory == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Pilih kategori resep'),
                                  backgroundColor: AppColors.warning,
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
