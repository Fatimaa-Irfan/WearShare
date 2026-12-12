class RequestModel {
  final String id;
  final String name;
  final String item;
  final String itemImage;
  final String type;
  final String status;
  final num fee; // borrow: rent (paid to owner)
  final num requestFee; // swap: request fee charged to requester
  final num securityAmount;
  final num nonRefundableAmount;
  final num refundableAmount;
  final String refundStatus;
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
    this.requestFee = 0,
    this.securityAmount = 0,
    this.nonRefundableAmount = 0,
    this.refundableAmount = 0,
    this.refundStatus = 'none',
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

  static num _num(dynamic v) =>
      v is num ? v : (num.tryParse(v?.toString() ?? '') ?? 0);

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

    String offeredTitle = '';
    String offeredImage = (json['exchangeImage'] ?? '').toString();
    if (exchangeData is Map) {
      offeredTitle = (exchangeData['title'] ?? '').toString();
      if (offeredImage.isEmpty) {
        offeredImage = _firstImage(exchangeData['images']) ?? '';
      }
    }

    return RequestModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: name,
      item: item,
      itemImage: itemImage,
      type: (json['type'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      fee: _num(json['fee']),
      requestFee: _num(json['requestFee']),
      securityAmount: _num(json['securityAmount']),
      nonRefundableAmount: _num(json['nonRefundableAmount']),
      refundableAmount: _num(json['refundableAmount']),
      refundStatus: (json['refundStatus'] ?? 'none').toString(),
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