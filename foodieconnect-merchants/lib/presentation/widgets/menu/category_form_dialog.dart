import 'package:flutter/material.dart';
import 'package:foodieconnectmerchant/core/theme/app_theme.dart';
import 'package:foodieconnectmerchant/data/models/menu/menu_category_model.dart';
import 'package:foodieconnectmerchant/data/models/menu/menu_category_request.dart';
import 'package:foodieconnectmerchant/l10n/generated/translations.g.dart';
import 'dart:math' as math;

/// 分类表单对话框
class CategoryFormDialog extends StatefulWidget {
  final MenuCategoryModel? category; // null for create, not null for edit
  final Function(MenuCategoryRequest) onSave;

  const CategoryFormDialog({super.key, this.category, required this.onSave});

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _sortController;
  bool _isActive = true;

  bool get _isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _nameController = TextEditingController(text: category?.name ?? '');
    _descriptionController = TextEditingController(
      text: category?.description ?? '',
    );
    _sortController = TextEditingController(
      text: category?.sortOrder.toString() ?? '0',
    );
    _isActive = category?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _sortController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    // 基础验证
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Translations.of(context).menu.categoryNameRequired),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final request = MenuCategoryRequest(
      name: _nameController.text,
      description: _descriptionController.text,
      sortOrder: int.tryParse(_sortController.text) ?? 0,
      isActive: _isActive,
    );

    widget.onSave(request);
    Navigator.of(context).pop(); // 关闭对话框
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: math.min(400, MediaQuery.of(context).size.width * 0.9),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isEdit ? t.menu.editCategory : t.menu.addCategory,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: t.menu.categoryName,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.category_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: t.menu.categoryDescription,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.description_outlined),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _sortController,
                    decoration: InputDecoration(
                      labelText: t.menu.categorySortOrder,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.sort),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.menu.categoryStatus,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Switch(
                            value: _isActive,
                            onChanged: (value) {
                              setState(() => _isActive = value);
                            },
                            activeThumbColor: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _isActive
                                  ? t.menu.categoryActive
                                  : t.menu.categoryInactive,
                              style: TextStyle(
                                fontSize: 13,
                                color: _isActive
                                    ? AppTheme.successColor
                                    : theme.colorScheme.error,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(t.menu.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(_isEdit ? t.menu.save : t.menu.addCategory),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
