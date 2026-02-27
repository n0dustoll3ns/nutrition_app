import 'package:flutter/material.dart';

class SearchField extends StatefulWidget {
  final String searchQuery;
  final Function(String) onSearchChanged;
  final VoidCallback onClearSearch;
  final bool isSearching;

  const SearchField({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.isSearching,
  });

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.text = widget.searchQuery;
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _controller.text) {
      _controller.text = widget.searchQuery;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (widget.searchQuery != _controller.text) {
      widget.onSearchChanged(_controller.text);
    }
  }

  void _clearSearch() {
    _controller.clear();
    widget.onClearSearch();
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      decoration: InputDecoration(
        hintText: 'Поиск продуктов...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _buildSuffixIcon(),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      textInputAction: TextInputAction.search,
      onSubmitted: (value) {
        if (value.isNotEmpty) {
          widget.onSearchChanged(value);
        }
      },
    );
  }

  Widget? _buildSuffixIcon() {
    if (widget.isSearching) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (widget.searchQuery.isNotEmpty) {
      return IconButton(
        icon: const Icon(Icons.clear),
        onPressed: _clearSearch,
        splashRadius: 20,
      );
    }

    // Иконка сканирования штрих-кода (заглушка)
    return IconButton(
      icon: const Icon(Icons.qr_code_scanner),
      onPressed: () {
        // TODO: Реализовать сканирование штрих-кода
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Сканирование штрих-кода будет реализовано позже'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      splashRadius: 20,
      tooltip: 'Сканировать штрих-код',
    );
  }
}