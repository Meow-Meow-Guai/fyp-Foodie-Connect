import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:foodieconnectmerchant/core/theme/app_theme.dart';
import 'package:foodieconnectmerchant/presentation/providers/menu_provider.dart';
import 'package:foodieconnectmerchant/data/models/menu/menu_category_model.dart';
import 'package:foodieconnectmerchant/presentation/widgets/menu/category_empty_state.dart';
import 'package:foodieconnectmerchant/presentation/widgets/menu/category_list_item.dart';
import 'package:foodieconnectmerchant/presentation/widgets/menu/category_form_dialog.dart';
import 'package:foodieconnectmerchant/l10n/generated/translations.g.dart';

/// 分类管理页面
class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      // 延迟初始化，避免在build阶段触发状态更新
      Future.microtask(() {
        if (mounted && !_isInitialized) {
          _loadCategoryData();
        }
      });
    }
  }

  /// 加载分类数据
  void _loadCategoryData() {
    final provider = Provider.of<MenuProvider>(context, listen: false);
    if (provider.categories.isEmpty) {
      provider.loadCategories();
    }
    _isInitialized = true;
  }

  /// 显示添加/编辑分类对话框
  void _showCategoryFormDialog([MenuCategoryModel? category]) {
    showDialog(
      context: context,
      builder: (ctx) => CategoryFormDialog(
        category: category,
        onSave: (request) async {
          final provider = Provider.of<MenuProvider>(context, listen: false);
          bool success;
          if (category == null) {
            // 添加分类
            success = await provider.createCategory(request);
            if (!context.mounted) return;
            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(Translations.of(context).menu.categoryAdded),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    Translations.of(context).menu.categoryAddFailed,
                  ),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            }
          } else {
            // 编辑分类
            success = await provider.updateCategory(category.id, request);
            if (!context.mounted) return;
            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(Translations.of(context).menu.categoryUpdated),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    Translations.of(context).menu.categoryUpdateFailed,
                  ),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            }
          }
        },
      ),
    );
  }

  /// 删除分类
  Future<void> _deleteCategory(int categoryId) async {
    final provider = Provider.of<MenuProvider>(context, listen: false);
    final success = await provider.deleteCategory(categoryId);
    if (!context.mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Translations.of(context).menu.categoryDeleted),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Translations.of(context).menu.categoryDeleteFailed),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  /// 切换分类状态
  Future<void> _toggleCategoryStatus(int categoryId, bool isActive) async {
    final provider = Provider.of<MenuProvider>(context, listen: false);
    final success = await provider.toggleCategoryStatus(categoryId, !isActive);
    if (!context.mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !isActive
                ? Translations.of(context).menu.categoryEnabled
                : Translations.of(context).menu.categoryDisabled,
          ),
          backgroundColor: !isActive
              ? AppTheme.successColor
              : AppTheme.warningColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Translations.of(context).menu.operationFailed),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<MenuProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(Translations.of(context).menu.categoryManagement),
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            elevation: 0,
          ),
          body: _buildBody(provider, theme),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showCategoryFormDialog(),
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildBody(MenuProvider provider, ThemeData theme) {
    if (provider.isCategoryLoading && provider.categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              Translations.of(context).menu.loadingCategories,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    if (provider.errorMessage != null) {
      return _buildErrorWidget(provider.errorMessage!, theme);
    }

    if (provider.categories.isEmpty) {
      return _buildEmptyWidget(theme);
    }

    return _buildCategoryList(provider, theme);
  }

  Widget _buildErrorWidget(String error, ThemeData theme) {
    return Builder(
      builder: (context) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: AppTheme.errorColor,
              ),
              const SizedBox(height: 16),
              Text(
                error,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.errorColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // 重新加载
                  if (context.mounted) {
                    Provider.of<MenuProvider>(
                      context,
                      listen: false,
                    ).loadCategories();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
                child: Text(Translations.of(context).menu.retry),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyWidget(ThemeData theme) {
    return const CategoryEmptyState();
  }

  Widget _buildCategoryList(MenuProvider provider, ThemeData theme) {
    return RefreshIndicator(
      color: theme.colorScheme.primary,
      onRefresh: () async {
        await provider.loadCategories();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.categories.length,
        itemBuilder: (context, index) {
          final category = provider.categories[index];
          return CategoryListItem(
            category: category,
            onEdit: () => _showCategoryFormDialog(category),
            onDelete: () => _showDeleteConfirmation(context, category.id),
            onToggleStatus: () =>
                _toggleCategoryStatus(category.id, category.isActive),
          );
        },
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, int categoryId) {
    final theme = Theme.of(context);
    final categoryName = Provider.of<MenuProvider>(
      context,
      listen: false,
    ).categories.firstWhere((c) => c.id == categoryId).name;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          surfaceTintColor: theme.colorScheme.surface,
          title: Text(Translations.of(context).menu.confirmDeleteCategory),
          content: Text(
            Translations.of(context).menu.deleteCategoryConfirmMessage
                .replaceAll('{name}', categoryName),
            style: TextStyle(color: theme.colorScheme.onSurface),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurface,
              ),
              child: Text(Translations.of(context).menu.cancel),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _deleteCategory(categoryId);
              },
              style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
              child: Text(Translations.of(context).menu.delete),
            ),
          ],
        );
      },
    );
  }
}
