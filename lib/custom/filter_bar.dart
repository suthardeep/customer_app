import 'package:aavak_egs/custom/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:get/get_utils/src/extensions/export.dart';

class FilterBar extends StatefulWidget {
  final List<String> quickFilters;
  final void Function(Map<String, dynamic> appliedFilters)? onApply;

  const FilterBar({
    super.key,
    this.quickFilters = const [
      'On Sale',
      'Top Rated',
      'Free Delivery',
      'Adidas',
      'Nike',
      'Summer Collection',
    ],
    this.onApply,
  });

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  final Set<String> _selectedQuick = {};

  void _showFilterBottomSheet() {
    showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.45,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            RangeValues range = const RangeValues(20, 80);
            final Set<String> selectedBrands = {};
            final Map<String, bool> ratings = {
              '4 Stars & Up': false,
              '3 Stars & Up': false,
            };

            return Container(
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: StatefulBuilder(
                builder: (context, setState) {
                  return Column(
                    children: [
                      const SizedBox(height: 12),
                      Container(
                        height: 5,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppColors.borderEE,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Filters',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  range = const RangeValues(0, 100);
                                  selectedBrands.clear();
                                  ratings.updateAll((key, value) => false);
                                });
                              },
                              child: const Text(
                                'Clear all',
                                style: TextStyle(color: AppColors.dangerPink),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.all(16),
                          children: [
                            const Text(
                              'Price Range',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            RangeSlider(
                              values: range,
                              min: 0,
                              max: 100,
                              divisions: 20,
                              labels: RangeLabels(
                                range.start.round().toString(),
                                range.end.round().toString(),
                              ),
                              activeColor: AppColors.primary,
                              inactiveColor: AppColors.borderEE,
                              onChanged: (v) => setState(() => range = v),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Brands',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: ['Adidas', 'Puma', 'Nike', 'Reebok'].map((b) {
                                final s = selectedBrands.contains(b);
                                return FilterChip(
                                  label: Text(b),
                                  selected: s,
                                  selectedColor: AppColors.primary,
                                  onSelected: (sel) => setState(
                                    () => sel
                                        ? selectedBrands.add(b)
                                        : selectedBrands.remove(b),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Customer Ratings',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Column(
                              children: ratings.keys.map((k) {
                                return CheckboxListTile(
                                  value: ratings[k],
                                  onChanged: (val) =>
                                      setState(() => ratings[k] = val ?? false),
                                  title: Text(k),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 80),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: CustomRaisedButton(
                          onTap: () {
                            Navigator.pop(context, {
                              'priceRange': [range.start, range.end],
                              'brands': selectedBrands.toList(),
                              'ratings': ratings.entries
                                  .where((e) => e.value)
                                  .map((e) => e.key)
                                  .toList(),
                            });
                          },
                          padding: 12,
                          text: 'Apply Filters',
                        ),
                      ).paddingAll(20),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    ).then((applied) {
      if (applied != null && widget.onApply != null) widget.onApply!(applied);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: widget.quickFilters.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Center(
              child: InkWell(
                onTap: _showFilterBottomSheet,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.borderEE),
                    borderRadius: BorderRadius.circular(8),
                    color: context.surfaceColor,
                  ),
                  child: Icon(Icons.tune_rounded, size: 20, color: context.textColor),
                ),
              ),
            );
          }

          final label = widget.quickFilters[index - 1];
          final selected = _selectedQuick.contains(label);

          return Center(
            child: FilterChip(
              label: Text(label),
              selected: selected,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  color: selected ? Colors.transparent : Colors.grey.shade300,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              onSelected: (s) => setState(
                () => s ? _selectedQuick.add(label) : _selectedQuick.remove(label),
              ),
            ),
          );
        },
      ),
    );
  }
}
