import 'dart:async';

import 'package:flutter/material.dart';

import '../models/clothing_item.dart';
import '../services/api_service.dart';
import '../widgets/app_button.dart';
import '../widgets/clothing_card.dart';
import 'item_details_screen.dart';

/* ============================================================
   EXPLORE
============================================================ */

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final searchController = TextEditingController();
  Timer? _debounce;

  List<ClothingItem> feedItems = [];
  bool loading = true;
  String? error;

  String? selectedCategory;
  String? selectedSize;

  static const categories = [
    'Dresses',
    'Shirts',
    'Jackets',
    'Coats',
    'Skirts',
    'Pants',
    'Shoes',
    'Accessories',
  ];

  static const sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final data = await ApiService.getItems(
        category: selectedCategory,
        size: selectedSize,
        search: searchController.text,
      );
      if (!mounted) return;
      setState(() => feedItems = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => error = ApiService.errorText(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => load());
  }

  void showFilters() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFF4EEE5),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(25, 5, 25, 25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Filters',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            selectedCategory = null;
                            selectedSize = null;
                          });
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Category',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories
                        .map(
                          (x) => FilterChip(
                        label: Text(x),
                        selected: selectedCategory == x,
                        onSelected: (v) {
                          setSheetState(() {
                            selectedCategory = v ? x : null;
                          });
                        },
                      ),
                    )
                        .toList(),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Size',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: sizes
                        .map(
                          (x) => ChoiceChip(
                        label: Text(x),
                        selected: selectedSize == x,
                        onSelected: (v) {
                          setSheetState(() {
                            selectedSize = v ? x : null;
                          });
                        },
                      ),
                    )
                        .toList(),
                  ),
                  const SizedBox(height: 28),
                  AppButton(
                    text: 'Apply Filters',
                    onPressed: () {
                      Navigator.pop(context);
                      load();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (feedItems.isEmpty) {
      return const Center(
        child: Text(
          'No items found.',
          style: TextStyle(color: Colors.black54),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: load,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: feedItems.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          childAspectRatio: .70,
        ),
        itemBuilder: (_, index) {
          final item = feedItems[index];

          return ClothingCard(
            item: item,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ItemDetailsScreen(item: item),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4EEE5),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                children: [
                  const Text(
                    'Explore',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: showFilters,
                    icon: Icon(
                      Icons.tune,
                      color: (selectedCategory != null || selectedSize != null)
                          ? Colors.black
                          : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                decoration: const InputDecoration(
                  hintText: 'Search clothes...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(child: buildBody()),
          ],
        ),
      ),
    );
  }
}