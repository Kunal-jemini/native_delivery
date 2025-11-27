import 'dart:convert';

// Main model that holds the order list and shipping address
class OrderListResponse {
  final List<UserOrderList> userOrderList;
  final Map<String, ShippingAddress> shippingAddress;

  OrderListResponse({
    required this.userOrderList,
    required this.shippingAddress,
  });

  factory OrderListResponse.fromJson(Map<String, dynamic> json) {
    var userOrderList = (json['user_order_list'] as List)
        .map((orderList) => UserOrderList.fromJson(orderList))
        .toList();

    var shippingAddress = (json['shipping_address'] as Map<String, dynamic>)
        .map((key, value) => MapEntry(key, ShippingAddress.fromJson(value)));

    return OrderListResponse(
      userOrderList: userOrderList,
      shippingAddress: shippingAddress,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_order_list': userOrderList.map((order) => order.toJson()).toList(),
      'shipping_address':
          shippingAddress.map((key, value) => MapEntry(key, value.toJson())),
    };
  }

  @override
  String toString() {
    return 'OrderListResponse(userOrderList: $userOrderList, shippingAddress: $shippingAddress)';
  }
}

// Model for the User Order List
class UserOrderList {
  final Map<String, List<OrderList>> userItemList;

  UserOrderList({required this.userItemList});

  factory UserOrderList.fromJson(Map<String, dynamic> json) {
    var userItemList = (json['user_item_list'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key,
            (value as List).map((item) => OrderList.fromJson(item)).toList()));

    return UserOrderList(userItemList: userItemList);
  }

  Map<String, dynamic> toJson() {
    return {
      'user_item_list': userItemList.map((key, value) =>
          MapEntry(key, value.map((item) => item.toJson()).toList())),
    };
  }

  @override
  String toString() {
    return 'UserOrderList(userItemList: $userItemList)';
  }
}

// Order List Model
class OrderList {
  final dynamic productId;
  final dynamic orderId;
  final dynamic shippingId;
  final dynamic addressId;
  final dynamic fullName;
  final dynamic userId;
  final dynamic orderNo;
  final dynamic deliveryStaffId;
  final dynamic totalAmount;
  final dynamic orderStatus;
  final dynamic itemStatus;
  final dynamic paymentType;
  final dynamic qty;
  final dynamic productUnit;
  final dynamic productWeight;
  final dynamic orderItemId;
  final dynamic productName;
  final String? additionalRemark;
  final String? additionalRemarkId;
  final String? additionalRemarkStatus;
  final dynamic orderType;
  final dynamic deliveryProof;
  final dynamic deliveryDate;
  final dynamic productImage;
  final String? reason;
  final dynamic msiQty;
  final dynamic modeDelivery;
  final dynamic startDate;
  final dynamic imagePath;

  OrderList({
    this.productId,
    this.orderId,
    this.shippingId,
    this.addressId,
    this.fullName,
    this.userId,
    this.orderNo,
    this.deliveryStaffId,
    this.totalAmount,
    this.orderStatus,
    this.itemStatus,
    this.paymentType,
    this.qty,
    this.productUnit,
    this.productWeight,
    this.orderItemId,
    this.productName,
    this.additionalRemark,
    this.additionalRemarkId,
    this.additionalRemarkStatus,
    this.orderType,
    this.deliveryProof,
    this.deliveryDate,
    this.productImage,
    this.reason,
    this.msiQty,
    this.modeDelivery,
    this.startDate,
    this.imagePath,
  });

  factory OrderList.fromJson(Map<String, dynamic> json) {
    return OrderList(
      productId: json['product_id'],
      orderId: json['order_id'],
      shippingId: json['shipping_id'],
      addressId: json['address_id'],
      fullName: json['full_name'],
      userId: json['user_id'],
      orderNo: json['order_no'],
      deliveryStaffId: json['delivery_staff_id'],
      totalAmount: json['total_amount'],
      orderStatus: json['order_status'],
      itemStatus: json['item_status'],
      paymentType: json['payment_type'],
      qty: json['qty'],
      productUnit: json['product_unit'],
      productWeight: json['product_weight'],
      orderItemId: json['order_item_id'],
      productName: json['product_name'],
      additionalRemark: json['additionl_remmark'] ?? '',
      additionalRemarkId: json['additionl_remmark_id'] ?? "",
      additionalRemarkStatus: json['additional_remmark_status'] ?? "",
      orderType: json['order_type'],
      deliveryProof: json['delivery_proof'],
      deliveryDate: json['delivery_date'],
      productImage: json['product_image'],
      reason: json['reason'],
      msiQty: json['msi_qty'],
      modeDelivery: json['mode_delivery'],
      startDate: json['start_date'],
      imagePath: json['image_path'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'order_id': orderId,
      'shipping_id': shippingId,
      'address_id': addressId,
      'full_name': fullName,
      'user_id': userId,
      'order_no': orderNo,
      'delivery_staff_id': deliveryStaffId,
      'total_amount': totalAmount,
      'order_status': orderStatus,
      'item_status': itemStatus,
      'payment_type': paymentType,
      'qty': qty,
      'product_unit': productUnit,
      'product_weight': productWeight,
      'order_item_id': orderItemId,
      'product_name': productName,
      'additionl_remmark': additionalRemark,
      "additionl_remmark_id": additionalRemarkId,
      "additional_remmark_status": additionalRemarkStatus,
      'order_type': orderType,
      'delivery_proof': deliveryProof,
      'delivery_date': deliveryDate,
      'product_image': productImage,
      'reason': reason,
      'msi_qty': msiQty,
      'mode_delivery': modeDelivery,
      'start_date': startDate,
      'image_path': imagePath,
    };
  }

  @override
  String toString() {
    return 'OrderList(productId: $productId, orderId: $orderId, shippingId: $shippingId, addressId: $addressId, fullName: $fullName, '
        'userId: $userId, orderNo: $orderNo, deliveryStaffId: $deliveryStaffId, totalAmount: $totalAmount, orderStatus: $orderStatus,'
        'itemStatus: $itemStatus, paymentType: $paymentType, qty: $qty, productUnit: $productUnit, productWeight: $productWeight, orderItemId: $orderItemId, productName: $productName, additionalRemark: $additionalRemark, additionalRemarkId:$additionalRemarkId, additionalRemarkStatus: $additionalRemarkStatus,orderType: $orderType, deliveryProof: $deliveryProof, deliveryDate: $deliveryDate, productImage: $productImage, reason: $reason, msiQty: $msiQty, modeDelivery: $modeDelivery, startDate: $startDate, imagePath: $imagePath)';
  }
}

// Shipping Address Model
class ShippingAddress {
  final dynamic userId;
  final String address;
  final String address2;
  final String landmark;
  final String city;
  final dynamic addressId;
  final dynamic latitude;
  final dynamic longitude;

  ShippingAddress({
    required this.userId,
    required this.address,
    required this.address2,
    required this.landmark,
    required this.city,
    required this.addressId,
    this.latitude,
    this.longitude,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    return ShippingAddress(
      userId: json['user_id'],
      address: json['address'],
      address2: json['address2'],
      landmark: json['landmark'] ?? '',
      city: json['city'],
      addressId: json['address_id'],
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'address': address,
      'address2': address2,
      'landmark': landmark,
      'city': city,
      'address_id': addressId,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  @override
  String toString() {
    return 'ShippingAddress(userId: $userId, address: $address, address2: $address2, '
        'landmark: $landmark, city: $city, addressId: $addressId, latitude: $latitude, '
        'longitude: $longitude)';
  }
}
