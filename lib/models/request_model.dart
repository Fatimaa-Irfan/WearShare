class RequestModel {
  final String id;
  final String name;
  final String item;
  final String itemImage;
  final String type;
  final String status;
  final num fee;
  final String offeredTitle;
  final String offeredImage;
  final String occasion;
  final String preferredColor;
  final String requiredSize;
  final String address;
  final String notes;
  final bool received;

  const RequestModel({
    required this.id,
    required this.name,
    required this.item,
    required this.itemImage,
    required this.type,
    required this.status,
    required this.fee,
    required this.offeredTitle,
    required this.offeredImage,
    required this.received,
    this.occasion = '',
    this.preferredColor = '',
    this.requiredSize = '',
    this.address = '',
    this.notes = '',
  });

  static String? _firstImage(dynamic value) {
    if (value is List && value.isNotEmpty) {
      final s = value.first.toString();
      return s.isEmpty ? null : s;
    }
    return null;
  }

  factory RequestModel.fromJson(
      Map<String, dynamic> json, {
        required bool received,
      }) {
    final other = received ? json['requester'] : json['owner'];
    final itemData = json['item'];
    final exchangeData = json['exchangeItem'];

    String name = '';
    if (other is Map) name = (other['name'] ?? '').toString();

    String item = '';
    String itemImage = '';
    if (itemData is Map) {
      item = (itemData['title'] ?? '').toString();
      itemImage = _firstImage(itemData['images']) ?? '';
    }

    // Swap offer: uploaded photo first, otherwise the offered item's photo
    String offeredTitle = '';
    String offeredImage = (json['exchangeImage'] ?? '').toString();
    if (exchangeData is Map) {
      offeredTitle = (exchangeData['title'] ?? '').toString();
      if (offeredImage.isEmpty) {
        offeredImage = _firstImage(exchangeData['images']) ?? '';
      }
    }

    final rawFee = json['fee'];
    final fee = rawFee is num
        ? rawFee
        : (num.tryParse(rawFee?.toString() ?? '') ?? 0);

    return RequestModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: name,
      item: item,
      itemImage: itemImage,
      type: (json['type'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      fee: fee,
      offeredTitle: offeredTitle,
      offeredImage: offeredImage,
      received: received,
      occasion: (json['occasion'] ?? '').toString(),
      preferredColor: (json['preferredColor'] ?? '').toString(),
      requiredSize: (json['requiredSize'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
    );
  }
}