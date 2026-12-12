import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../fee_rules.dart';
import '../services/api_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../models/clothing_item.dart';

/* ============================================================
   ADD ITEM
============================================================ */

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  static const _sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

  bool swap = true;
  bool borrow = false;
  bool donate = false;
  bool loading = false;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final feeController = TextEditingController();
  final itemValueController = TextEditingController();

  String category = 'Party Wear';
  String size = 'M';

  List<String> imagePaths = [];

  double? latitude;
  double? longitude;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    feeController.dispose();
    itemValueController.dispose();
    super.dispose();
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> getLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      if (!mounted) return;
      showMessage('Please turn on GPS.');
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      showMessage('Location permission denied.');
      return;
    }

    final position = await Geolocator.getCurrentPosition();
    if (!mounted) return;
    setState(() {
      latitude = position.latitude;
      longitude = position.longitude;
    });
  }

  Future<void> pickPhotos() async {
    try {
      final picked = await ImagePicker().pickMultiImage(imageQuality: 80);
      if (picked.isEmpty) return;
      setState(() {
        imagePaths = picked.take(3).map((x) => x.path).toList();
      });
    } catch (e) {
      showMessage('Could not select photos.');
    }
  }

  void resetForm() {
    titleController.clear();
    descriptionController.clear();
    feeController.clear();
    itemValueController.clear();
    setState(() {
      swap = true;
      borrow = false;
      donate = false;
      category = 'Party Wear';
      size = 'M';
      imagePaths = [];
    });
  }

  // Digits only. Commas are removed (10,000 becomes 10000).
  int? get _parsedValue =>
      int.tryParse(itemValueController.text.trim().replaceAll(',', ''));

  String get valueHint {
    final rule = categoryRules[category];
    if (rule == null) return '';
    return 'Allowed value: ${formatRs(rule.min)} to ${formatRs(rule.max)}\n'
        'Listing fee ($listingPercent%): ${formatRs(listingFeeFor(category))}';
  }

  Future<void> publish() async {
    // 1. Form validation
    if (titleController.text.trim().isEmpty) {
      showMessage('Please enter an item title.');
      return;
    }

    if (imagePaths.isEmpty) {
      showMessage('Please add at least one photo.');
      return;
    }

    if (!swap && !borrow && !donate) {
      showMessage('Choose at least one: Swap, Borrow or Donate.');
      return;
    }

    final value = _parsedValue;
    final rule = categoryRules[category];
    if (value == null) {
      showMessage('Please enter the item value.');
      return;
    }
    if (rule != null && (value < rule.min || value > rule.max)) {
      showMessage(
        'Value for $category must be between '
            '${formatRs(rule.min)} and ${formatRs(rule.max)}.',
      );
      return;
    }

    if (latitude == null || longitude == null) {
      showMessage('Location is required. Please tap "Use my location".');
      return;
    }

    // 2. Listing fee must be paid before the item is saved
    final fee = listingFeeFor(category);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Listing fee'),
        content: Text(
          'To list this item you must pay a listing fee of ${formatRs(fee)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Pay & Publish'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => loading = true);

    try {
      // 3. Create and confirm the listing payment
      final paymentId = await ApiService.createListingPayment(
        category: category,
      );

      // 4. Save the item, linked to the paid listing fee
      final res = await ApiService.createItem(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        category: category,
        size: size,
        swap: swap,
        borrow: borrow,
        donate: donate,
        borrowingFee: borrow ? feeController.text.trim() : '0',
        itemValue: value,
        paymentId: paymentId,
        imagePaths: imagePaths,
        latitude: latitude!,
        longitude: longitude!,
      );

      final listingFee = res is Map ? res['listingFee'] : null;

      if (!mounted) return;

      await showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Item Published'),
          content: Text(
            listingFee is num
                ? 'Your item has been added.\n'
                'Listing fee paid: ${formatRs(listingFee)}'
                : 'Your item has been added to WearShare.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Done'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      resetForm();
    } catch (e) {
      if (!mounted) return;
      showMessage(ApiService.errorText(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Item',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 5, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Photos',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Row(
              children: List.generate(
                3,
                    (index) => Expanded(
                  child: GestureDetector(
                    onTap: pickPhotos,
                    child: Container(
                      margin: EdgeInsets.only(right: index == 2 ? 0 : 10),
                      height: 120,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: index < imagePaths.length
                          ? Image.file(
                        File(imagePaths[index]),
                        fit: BoxFit.cover,
                      )
                          : const Icon(
                        Icons.add_a_photo_outlined,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 25),
            AppTextField(
              controller: titleController,
              label: 'Item Title',
              icon: Icons.checkroom_outlined,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: descriptionController,
              label: 'Description',
              icon: Icons.description_outlined,
              maxLines: 4,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: categoryRules.keys
                  .map((x) => DropdownMenuItem(value: x, child: Text(x)))
                  .toList(),
              onChanged: (v) {
                setState(() => category = v ?? category);
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: itemValueController,
              label: 'Item value (Rs.)',
              icon: Icons.sell_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                valueHint,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: size,
              decoration: const InputDecoration(labelText: 'Size'),
              items: _sizes
                  .map((x) => DropdownMenuItem(value: x, child: Text(x)))
                  .toList(),
              onChanged: (v) {
                setState(() => size = v ?? size);
              },
            ),
            const SizedBox(height: 22),
            const Text(
              'Available For',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Swap'),
              subtitle: const Text('Exchange this item for another item'),
              value: swap,
              onChanged: (v) => setState(() => swap = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Borrow'),
              subtitle: const Text('Allow someone to borrow this item'),
              value: borrow,
              onChanged: (v) => setState(() => borrow = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Donate'),
              subtitle: const Text('Give this item away'),
              value: donate,
              onChanged: (v) => setState(() => donate = v),
            ),
            if (borrow) ...[
              const SizedBox(height: 10),
              AppTextField(
                controller: feeController,
                label: 'Borrowing Fee (rent per borrow)',
                icon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
              ),
            ],
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: getLocation,
              icon: const Icon(Icons.my_location),
              label: Text(
                latitude == null ? 'Use my location' : 'Location added',
              ),
            ),
            const SizedBox(height: 25),
            AppButton(
              text: loading ? 'Processing...' : 'Publish Item',
              onPressed: loading ? null : publish,
            ),
          ],
        ),
      ),
    );
  }
}