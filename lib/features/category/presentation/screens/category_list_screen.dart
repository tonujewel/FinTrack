import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/category_providers.dart';
import '../../../../core/constants/constants.dart';

/// Category list screen showing all categories organized by type
class CategoryListScreen extends ConsumerWidget {
  const CategoryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/categories/create'),
          ),
        ],
      ),
      body: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.category, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No categories yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap + to create your first category',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Separate categories by type
          final expenseCategories =
              categories.where((c) => c.type == CategoryType.expense || c.type == CategoryType.both).toList();
          final incomeCategories =
              categories.where((c) => c.type == CategoryType.income || c.type == CategoryType.both).toList();

          // Organize into parent-child structure
          final expenseRoots = expenseCategories.where((c) => c.parentId == null).toList();
          final incomeRoots = incomeCategories.where((c) => c.parentId == null).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (expenseRoots.isNotEmpty) ...[
                const Text(
                  'Expense Categories',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...expenseRoots.map((category) => _buildCategoryTree(
                      context,
                      category,
                      expenseCategories,
                      Colors.red,
                    )),
                const SizedBox(height: 24),
              ],
              if (incomeRoots.isNotEmpty) ...[
                const Text(
                  'Income Categories',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...incomeRoots.map((category) => _buildCategoryTree(
                      context,
                      category,
                      incomeCategories,
                      Colors.green,
                    )),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(categoriesStreamProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTree(
    BuildContext context,
    dynamic category,
    List<dynamic> allCategories,
    Color color,
  ) {
    // Find subcategories
    final subcategories = allCategories.where((c) => c.parentId == category.id).toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              child: Icon(
                category.icon != null
                    ? IconData(int.parse(category.icon!), fontFamily: 'MaterialIcons')
                    : Icons.category,
                color: color,
              ),
            ),
            title: Text(
              category.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: category.type == CategoryType.both
                ? const Text('Income & Expense', style: TextStyle(fontSize: 12))
                : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (subcategories.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${subcategories.length}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () => context.push('/categories/${category.id}'),
          ),
          // Show subcategories
          if (subcategories.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 32, right: 16, bottom: 8),
              child: Column(
                children: subcategories.map((subcat) {
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      subcat.icon != null
                          ? IconData(int.parse(subcat.icon!), fontFamily: 'MaterialIcons')
                          : Icons.subdirectory_arrow_right,
                      size: 20,
                      color: color.withOpacity(0.7),
                    ),
                    title: Text(subcat.name),
                    trailing: const Icon(Icons.chevron_right, size: 16),
                    onTap: () => context.push('/categories/${subcat.id}'),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
