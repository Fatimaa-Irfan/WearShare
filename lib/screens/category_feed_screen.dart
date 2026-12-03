import 'dart:async';

import 'package:flutter/material.dart';

import '../models/clothing_item.dart';
import '../services/api_service.dart';
import '../widgets/clothing_card.dart';
import 'item_details_screen.dart';

/* ============================================================
   CATEGORY FEED
============================================================ */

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

  List<ClothingItem> feedItems = [];
  bool loading = true;
  String? error;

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
    _debounce = Timer(const Duration(milliseconds: 400), load);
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

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: feedItems.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
        childAspectRatio: .70,
      ),
      itemBuilder: (_, index) {
        return ClothingCard(
          item: feedItems[index],
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ItemDetailsScreen(item: feedItems[index]),
              ),
            );
          },
        );
      },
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
                  onPressed: () {},
                  icon: const Icon(Icons.sort),
                ),
              ],
            ),
          ),
          Expanded(child: buildBody()),
        ],
      ),
    );
  }
}