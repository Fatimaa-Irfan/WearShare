import 'package:flutter/material.dart';

import '../models/clothing_item.dart';
import '../services/api_service.dart';
import '../widgets/clothing_card.dart';
import '../widgets/logo.dart';
import 'category_feed_screen.dart';
import 'explore_screen.dart';
import 'item_details_screen.dart';
import 'notifications_screen.dart';

/* ============================================================
   HOME
============================================================ */

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController pageController = PageController(
    viewportFraction: .88,
  );

  List<ClothingItem> feedItems = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  Future<void> loadItems() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final data = await ApiService.getItems();
      if (!mounted) return;
      setState(() => feedItems = data.take(6).toList());
    } catch (e) {
      if (!mounted) return;
      setState(() => error = ApiService.errorText(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget _statusBox(Widget child) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
        child: Center(child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: loadItems,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: const Color(0xFFF4EEE5),
              leading: Builder(
                builder: (context) {
                  return IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  );
                },
              ),
              title: const Logo(),
              centerTitle: true,
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                    );
                  },
                  icon: const Icon(Icons.notifications_none),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(20, 15, 20, 20),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.favorite_border,
                      color: Colors.white,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Give clothes a second life. Donate what you no longer wear.',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 310,
                child: PageView.builder(
                  controller: pageController,
                  itemCount: 3,
                  itemBuilder: (_, index) {
                    final data = [
                      ['SWAP', 'Refresh your wardrobe without spending more.'],
                      ['BORROW', 'Find the perfect outfit for your next event.'],
                      ['DONATE', 'Pass on clothes that deserve another life.'],
                    ][index];

                    return Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: index == 0
                            ? Colors.black
                            : index == 1
                            ? const Color(0xFFD9C9B6)
                            : const Color(0xFFE4DDD3),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            data[0],
                            style: TextStyle(
                              fontSize: 35,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                              color: index == 0 ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            data[1],
                            style: TextStyle(
                              fontSize: 15,
                              color: index == 0
                                  ? Colors.white70
                                  : Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CategoryFeedScreen(
                                      title: data[0],
                                      type: data[0].toLowerCase(),
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: index == 0
                                    ? Colors.white
                                    : Colors.black,
                                foregroundColor: index == 0
                                    ? Colors.black
                                    : Colors.white,
                                padding:
                                const EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: Text('Explore ${data[0]}'),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Trending Nearby',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ExploreScreen(),
                          ),
                        );
                      },
                      child: const Text('See All'),
                    ),
                  ],
                ),
              ),
            ),
            if (loading)
              _statusBox(const CircularProgressIndicator())
            else if (error != null)
              _statusBox(
                Column(
                  children: [
                    Text(
                      error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: loadItems,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else if (feedItems.isEmpty)
                _statusBox(
                  const Text(
                    'No items yet. Be the first to add one!',
                    style: TextStyle(color: Colors.black54),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                          (_, index) => ClothingCard(
                        item: feedItems[index],
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ItemDetailsScreen(item: feedItems[index]),
                            ),
                          );
                        },
                      ),
                      childCount: feedItems.length,
                    ),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 16,
                      childAspectRatio: .70,
                    ),
                  ),
                ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 30),
            ),
          ],
        ),
      ),
    );
  }
}