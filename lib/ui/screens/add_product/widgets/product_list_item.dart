import 'package:flutter/material.dart';
import 'package:nutrition_app/ui/screens/add_product/models/portion.dart';

class ProductListItem extends StatefulWidget {
  final ProductDisplayItem product;
  final bool isAdding;
  final VoidCallback onQuickAdd;
  final Function(double, String) onAddWithAmount;

  const ProductListItem({
    super.key,
    required this.product,
    required this.isAdding,
    required this.onQuickAdd,
    required this.onAddWithAmount,
  });

  @override
  State<ProductListItem> createState() => _ProductListItemState();
}

class _ProductListItemState extends State<ProductListItem> {
  bool _isExpanded = false;
  final TextEditingController _amountController = TextEditingController();
  String _selectedUnit = 'g';
  double _customAmount = 100.0;

  @override
  void initState() {
    super.initState();
    _amountController.text = _customAmount.toStringAsFixed(0);
    _amountController.addListener(_onAmountChanged);
    _selectedUnit = widget.product.standardPortion.unit;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _onAmountChanged() {
    final text = _amountController.text;
    if (text.isNotEmpty) {
      final value = double.tryParse(text);
      if (value != null && value > 0) {
        setState(() {
          _customAmount = value;
        });
      }
    }
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (!_isExpanded) {
        _amountController.text = widget.product.standardPortion.amount.toStringAsFixed(0);
        _selectedUnit = widget.product.standardPortion.unit;
      }
    });
  }

  void _addWithCustomAmount() {
    if (_customAmount > 0) {
      widget.onAddWithAmount(_customAmount, _selectedUnit);
      _toggleExpanded();
    }
  }

  Map<String, double> _calculateCustomMacronutrients() {
    final ratio = _customAmount / 100.0; // Базовое количество - 100г
    final standardMacros = widget.product.macronutrients;
    
    return {
      'calories': (standardMacros['calories'] ?? 0) * ratio,
      'protein': (standardMacros['protein'] ?? 0) * ratio,
      'fat': (standardMacros['fat'] ?? 0) * ratio,
      'carbs': (standardMacros['carbs'] ?? 0) * ratio,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: Column(
          children: [
            // Основная строка продукта
            _buildMainRow(context),
            
            // Расширенная область для ввода количества
            if (_isExpanded) _buildExpandedArea(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMainRow(BuildContext context) {
    final standardMacros = widget.product.macronutrients;
    
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: _buildProductIcon(context),
      title: Text(
        widget.product.name,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: _buildNutritionInfo(context, standardMacros),
      trailing: _buildActionButtons(context),
      onTap: widget.isAdding ? null : widget.onQuickAdd,
    );
  }

  Widget _buildProductIcon(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: widget.product.isRecipe
            ? Theme.of(context).colorScheme.secondaryContainer
            : Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        widget.product.isRecipe ? Icons.restaurant : Icons.fastfood,
        color: widget.product.isRecipe
            ? Theme.of(context).colorScheme.onSecondaryContainer
            : Theme.of(context).colorScheme.onPrimaryContainer,
        size: 20,
      ),
    );
  }

  Widget _buildNutritionInfo(BuildContext context, Map<String, double> macros) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${widget.product.standardPortion.label} • '
          '${macros['calories']?.toStringAsFixed(0) ?? '0'} ккал',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            _buildMacroChip(context, 'Б', macros['protein'] ?? 0),
            const SizedBox(width: 4),
            _buildMacroChip(context, 'Ж', macros['fat'] ?? 0),
            const SizedBox(width: 4),
            _buildMacroChip(context, 'У', macros['carbs'] ?? 0),
          ],
        ),
      ],
    );
  }

  Widget _buildMacroChip(BuildContext context, String label, double value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$label ${value.toStringAsFixed(1)}г',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    if (widget.isAdding) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: _toggleExpanded,
          iconSize: 20,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(
            minWidth: 36,
            minHeight: 36,
          ),
          tooltip: 'Добавить с выбором количества',
        ),
      ],
    );
  }

  Widget _buildExpandedArea(BuildContext context) {
    final customMacros = _calculateCustomMacronutrients();
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          const Divider(),
          const SizedBox(height: 12),
          
          // Ввод количества
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amountController,
                  decoration: InputDecoration(
                    labelText: 'Количество',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    suffixText: _selectedUnit,
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _selectedUnit,
                items: ['g', 'ml', 'kg', 'l', 'шт']
                    .map((unit) => DropdownMenuItem(
                          value: unit,
                          child: Text(unit),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedUnit = value;
                    });
                  }
                },
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Информация о добавляемых КБЖУ
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Будет добавлено:',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMacroInfoItem(context, 'Ккал', customMacros['calories'] ?? 0, ''),
                    _buildMacroInfoItem(context, 'Белки', customMacros['protein'] ?? 0, 'г'),
                    _buildMacroInfoItem(context, 'Жиры', customMacros['fat'] ?? 0, 'г'),
                    _buildMacroInfoItem(context, 'Углеводы', customMacros['carbs'] ?? 0, 'г'),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Кнопки действий
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _toggleExpanded,
                  child: const Text('Отмена'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _addWithCustomAmount,
                  child: const Text('Добавить'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroInfoItem(BuildContext context, String label, double value, String unit) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          '${value.toStringAsFixed(value < 1 ? 1 : 0)}$unit',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}