import '../../core/utils/parse.dart';

enum AddressLabel {
  home,
  work,
  other;

  static AddressLabel from(String? v) => AddressLabel.values.firstWhere(
        (e) => e.name == v,
        orElse: () => AddressLabel.home,
      );

  String get display => switch (this) {
        AddressLabel.home => 'Home',
        AddressLabel.work => 'Work',
        AddressLabel.other => 'Other',
      };
}

/// Delivery address. Firestore path: `users/{uid}/addresses/{addressId}`.
class AddressModel {
  final String id;
  final AddressLabel label;
  final String fullAddress;
  final String? landmark;
  final String pincode;
  final String? receiverName;
  final String? receiverPhone;
  final double? lat;
  final double? lng;
  final bool isDefault;
  final DateTime createdAt;

  const AddressModel({
    required this.id,
    this.label = AddressLabel.home,
    required this.fullAddress,
    this.landmark,
    required this.pincode,
    this.receiverName,
    this.receiverPhone,
    this.lat,
    this.lng,
    this.isDefault = false,
    required this.createdAt,
  });

  String get oneLine => [
        fullAddress.trim(),
        if ((landmark ?? '').trim().isNotEmpty) 'near ${landmark!.trim()}',
        pincode,
      ].join(', ');

  factory AddressModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return AddressModel(
      id: Parse.str(map['id'], id ?? ''),
      label: AddressLabel.from(Parse.str(map['label'], 'home')),
      fullAddress: Parse.str(map['fullAddress']),
      landmark: Parse.strOrNull(map['landmark']),
      pincode: Parse.str(map['pincode']),
      receiverName: Parse.strOrNull(map['receiverName']),
      receiverPhone: Parse.strOrNull(map['receiverPhone']),
      lat: map['lat'] == null ? null : Parse.decimal(map['lat']),
      lng: map['lng'] == null ? null : Parse.decimal(map['lng']),
      isDefault: Parse.boolean(map['isDefault']),
      createdAt: Parse.dateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label.name,
        'fullAddress': fullAddress,
        'landmark': landmark,
        'pincode': pincode,
        'receiverName': receiverName,
        'receiverPhone': receiverPhone,
        'lat': lat,
        'lng': lng,
        'isDefault': isDefault,
        'createdAt': createdAt.toIso8601String(),
      };

  AddressModel copyWith({
    AddressLabel? label,
    String? fullAddress,
    String? landmark,
    String? pincode,
    String? receiverName,
    String? receiverPhone,
    double? lat,
    double? lng,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id,
      label: label ?? this.label,
      fullAddress: fullAddress ?? this.fullAddress,
      landmark: landmark ?? this.landmark,
      pincode: pincode ?? this.pincode,
      receiverName: receiverName ?? this.receiverName,
      receiverPhone: receiverPhone ?? this.receiverPhone,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt,
    );
  }
}
