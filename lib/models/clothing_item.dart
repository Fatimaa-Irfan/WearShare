/* ============================================================
   DATA
============================================================ */

// 1500 -> "Rs. 1,500"
String formatRs(num n) {
  final digits = n.toInt().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ',',
  );
  return 'Rs. $digits';
}

// Reads a true/false flag that the backend may send under either name
bool _flag(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value == true || value == 'true') return true;
  }
  return false;
}

class ClothingItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final String size;
  final String location;
  final String price;
  final num fee; // borrowing fee as a number
  final String image; // emoji fallback when there is no photo
  final String? imageUrl; // full photo URL from the backend
  final bool swap;
  final bool borrow;
  final bool donate;

  const ClothingItem({
    this.id = '',
    required this.title,
    this.description = '',
    required this.category,
    required this.size,
    required this.location,
    required this.price,
    this.fee = 0,
    required this.image,
    this.imageUrl,
    this.swap = false,
    this.borrow = false,
    this.donate = false,
  });

  // The backend already sends full image URLs, so serverUrl is not needed.
  // The parameter stays so existing calls in api_service.dart still compile.
  factory ClothingItem.fromJson(
      Map<String, dynamic> json, {
        String serverUrl = '',
      }) {
    final images = (json['images'] as List?) ?? [];
    final category = (json['category'] ?? '').toString();

    final rawFee = json['price'];
    final fee = rawFee is num
        ? rawFee
        : (num.tryParse(rawFee?.toString() ?? '') ?? 0);

    // Backend sends "2.1 km away" in `location` when lat/lng are given,
    // otherwise the city name. Older responses may use `distanceText`.
    String location = (json['location'] ?? json['distanceText'] ?? '').toString();
    if (location.isEmpty) location = (json['city'] ?? '').toString();

    final firstImage = images.isNotEmpty ? images.first.toString() : null;

    return ClothingItem(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: category,
      size: (json['size'] ?? '').toString(),
      location: location,
      price: fee == 0 ? 'Free' : formatRs(fee),
      fee: fee,
      image: _emojiFor(category),
      imageUrl:
      (firstImage != null && firstImage.isNotEmpty) ? firstImage : null,
      // List API sends "swap/borrow/donate", older responses send "isSwap" etc.
      swap: _flag(json, ['swap', 'isSwap']),
      borrow: _flag(json, ['borrow', 'isBorrow']),
      donate: _flag(json, ['donate', 'isDonate']),
    );
  }

  static String _emojiFor(String category) {
    switch (category) {
      case 'Dresses':
      case 'Skirts':
        return '👗';
      case 'Shirts':
        return '👕';
      case 'Jackets':
      case 'Coats':
        return '🧥';
      case 'Pants':
        return '👖';
      case 'Shoes':
        return '👟';
      case 'Accessories':
        return '👜';
      default:
        return '👕';
    }
  }
}