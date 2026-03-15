
// core/widgets/searchable_dropdown_field.dart

import 'package:flutter/material.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';

class SearchableDropdownField<T> extends StatefulWidget {
  final String hint;
  final TextEditingController textController;
  final List<T> items;
  final String Function(T) itemLabel;
  final T? selectedItem;
  final void Function(T? item) onSelected;
  final bool isLoading;
  final bool enabled;

  const SearchableDropdownField({
    super.key,
    required this.hint,
    required this.textController,
    required this.items,
    required this.itemLabel,
    required this.onSelected,
    this.selectedItem,
    this.isLoading = false,
    this.enabled = true,
  });

  @override
  State<SearchableDropdownField<T>> createState() =>
      _SearchableDropdownFieldState<T>();
}

class _SearchableDropdownFieldState<T>
    extends State<SearchableDropdownField<T>> {
  final FocusNode _focusNode = FocusNode();
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  List<T> _filtered = [];
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _openOverlay();
      } else {
        _closeOverlay();
      }
    });
  }

  @override
  void didUpdateWidget(SearchableDropdownField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Refresh filtered list when items change (e.g. after API load)
    if (oldWidget.items != widget.items) {
      _filtered = _applyFilter(widget.textController.text);
      if (_isOpen) {
        _overlayEntry?.markNeedsBuild();
      }
    }
  }

  List<T> _applyFilter(String query) {
    if (query.isEmpty) return widget.items;
    return widget.items
        .where((item) => widget
        .itemLabel(item)
        .toLowerCase()
        .contains(query.toLowerCase()))
        .toList();
  }

  void _openOverlay() {
    if (_isOpen) return;
    _filtered = _applyFilter(widget.textController.text);
    _overlayEntry = _buildOverlay();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _closeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _isOpen = false);
  }

  OverlayEntry _buildOverlay() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 4),
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(14),
            child: StatefulBuilder(
              builder: (ctx, setOverlayState) {
                return Container(
                  constraints: const BoxConstraints(maxHeight: 220),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: widget.isLoading
                      ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                      : _filtered.isEmpty
                      ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: AppText(
                      widget.textController.text.isEmpty
                          ? 'No options available'
                          : 'No match — your text will be used as-is',
                      style: AppTextStyle.bodySmall,
                      color: AppColors.textSecondary,
                    ),
                  )
                      : ListView.separated(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: AppColors.border,
                    ),
                    itemBuilder: (_, i) {
                      final item = _filtered[i];
                      final label = widget.itemLabel(item);
                      final isSelected =
                          widget.selectedItem == item;
                      return InkWell(
                        onTap: () {
                          widget.onSelected(item);
                          _focusNode.unfocus();
                        },
                        child: Container(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.08)
                              : null,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: AppText(
                                  label,
                                  style: AppTextStyle.bodyMedium,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check,
                                    size: 16,
                                    color: AppColors.primary),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _closeOverlay();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: widget.textController,
        focusNode: _focusNode,
        enabled: widget.enabled,
        onChanged: (val) {
          // Typing clears the selected item (free-text mode)
          if (widget.selectedItem != null &&
              widget.itemLabel(widget.selectedItem!) != val) {
            widget.onSelected(null);
          }
          setState(() {
            _filtered = _applyFilter(val);
          });
          _overlayEntry?.markNeedsBuild();
        },
        decoration: InputDecoration(
          hintText: widget.hint,
          filled: true,
          fillColor: widget.enabled
              ? AppColors.backgroundLight
              : AppColors.backgroundLight.withOpacity(0.5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: widget.isLoading
              ? const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
              : AnimatedRotation(
            turns: _isOpen ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            child: Icon(
              Icons.keyboard_arrow_down,
              color: _isOpen ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}