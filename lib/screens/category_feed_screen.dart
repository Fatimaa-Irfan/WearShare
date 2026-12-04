import 'dart:async';

import 'package:flutter/material.dart';

import '../models/clothing_item.dart';
import '../services/api_service.dart';
import '../widgets/clothing_card.dart';
import 'item_details_screen.dart';

/* ============================================================
   CATEGORY FEED (Swap / Borrow / Donate lists)
============================================================ */

enum SortOption { newest, priceLow, priceHigh, nearest }

class CategoryFeedScreen extends StatefulWidget {
  final String title;
  final String type; // swap | borrow | donate

  const CategoryFeedScreen({
    super.key,
    required this.title,
    required this.type,
  });

  @override
  State<CategoryFeedScreen> createState() => _CategoryFeedScreenState();
}

class _CategoryFeedScreenState extends State<CategoryFeedScreen> {
  final searchController = TextEditingController();
  Timer? _debounce;

  List<ClothingItem> items = [];
  bool loading = true;
  String? error;

  SortOption sort = SortOption.newest;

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
        type: widget.type,
        search: searchController.text,
      );
      if (!mounted) return;
      setState(() => items = data);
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

  // Price text like "Rs. 1,500" or "Free" -> number for sorting
  num _priceValue(ClothingItem item) => item.fee;

  List<ClothingItem> get sortedItems {
    final list = [...items];
    switch (sort) {
      case SortOption.newest:
      // Backend already returns newest first, keep order
        break;
      case SortOption.priceLow:
        list.sort((a, b) => _priceValue(a).compareTo(_priceValue(b)));
        break;
      case SortOption.priceHigh:
        list.sort((a, b) => _priceValue(b).compareTo(_priceValue(a)));
        break;
      case SortOption.nearest:
      // Backend sorts by distance when lat/lng are sent; keep server order
        break;
    }
    return list;
  }

  String _sortLabel(SortOption o) {
    switch (o) {
      case SortOption.newest:
        return 'Newest first';
      case SortOption.priceLow:
        return 'Price: low to high';
      case SortOption.priceHigh:
        return 'Price: high to low';
      case SortOption.nearest:
        return 'Nearest first';
    }
  }

  void showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFF4EEE5),
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sort by',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                for (final option in SortOption.values)
                  RadioListTile<SortOption>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_sortLabel(option)),
                    value: option,
                    groupValue: sort,
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => sort = v);
                      Navigator.pop(sheetContext);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _body() {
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

    final list = sortedItems;

    if (list.isEmpty) {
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
        itemCount: list.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          childAspectRatio: .70,
        ),
        itemBuilder: (_, index) {
          final item = list[index];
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
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    decoration: const InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: showSortSheet,
                  icon: const Icon(Icons.sort),
                ),
              ],
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }
}