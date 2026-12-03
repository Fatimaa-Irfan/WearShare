class RequestModel {
  final String id;
  final String name;
  final String item;
  final String type;
  final String status;
  final num fee;
  final bool received;

  const RequestModel({
    required this.id,
    required this.name,
    required this.item,
    required this.type,
    required this.status,
    required this.fee,
    required this.received,
  });

  factory RequestModel.fromJson(
      Map<String, dynamic> json, {
        required bool received,
      }) {
    final other = received ? json['requester'] : json['owner'];
    final itemData = json['item'];

    String name = '';
    if (other is Map) name = (other['name'] ?? '').toString();

    String item = '';
    if (itemData is Map) item = (itemData['title'] ?? '').toString();

    final rawFee = json['fee'];
    final fee = rawFee is num
        ? rawFee
        : (num.tryParse(rawFee?.toString() ?? '') ?? 0);

    return RequestModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: name,
      item: item,
      type: (json['type'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      fee: fee,
      received: received,
    );
  }
}