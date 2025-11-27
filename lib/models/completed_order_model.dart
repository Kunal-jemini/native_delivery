class CompletedOrderModel {
  final dynamic success;
  final dynamic deliverOrderCount;
  final dynamic undeliverCount;
  final dynamic collectionTime;
  final dynamic completedTime;
  final dynamic distance;
  final dynamic totalCash;
  final List<CompletedOrder>? completedOrders;
  final dynamic text;

  CompletedOrderModel({
    this.success,
    this.deliverOrderCount,
    this.undeliverCount,
    this.collectionTime,
    this.completedTime,
    this.distance,
    this.totalCash,
    this.completedOrders,
    this.text,
  });

  factory CompletedOrderModel.fromJson(Map<String, dynamic> json) {
    return CompletedOrderModel(
      success: json['success'],
      deliverOrderCount: int.tryParse(json['deliver_order_count'].toString()),
      undeliverCount: int.tryParse(json['undeliver_count'].toString()),
      collectionTime: json['collection_time'],
      completedTime: json['completed_time'],
      distance: json['distance'],
      totalCash: json['total_cash'],
      completedOrders: (json['CompletedOrder'] as List)
          .map((order) => CompletedOrder.fromJson(order))
          .toList(),
      text: json['text'],
    );
  }

  @override
  String toString() {
    return 'CompletedOrderModel(success: $success, deliverOrderCount: $deliverOrderCount, undeliverCount: $undeliverCount, '
        'collectionTime: $collectionTime, completedTime: $completedTime, distance: $distance, totalCash: $totalCash, '
        'completedOrders: ${completedOrders?.map((order) => order.toString()).toList()}, text: $text)';
  }
}

class CompletedOrder {
  final dynamic userName;
  final dynamic userId;
  final dynamic addressId;
  final dynamic deliveryDate;
  final dynamic deliveryStaffId;
  final dynamic deliveryProof;
  final dynamic deliveryMode;
  final List<UserItemList>? userItemList;
  final Address? address;

  CompletedOrder({
    this.userName,
    this.userId,
    this.addressId,
    this.deliveryDate,
    this.deliveryStaffId,
    this.deliveryProof,
    this.deliveryMode,
    this.userItemList,
    this.address,
  });

  factory CompletedOrder.fromJson(Map<String, dynamic> json) {
    return CompletedOrder(
      userName: json['user_name'],
      userId: json['user_id'],
      addressId: json['address_id'],
      deliveryDate: json['delivery_date'],
      deliveryStaffId: json['delivery_staff_id'],
      deliveryProof: json['delivery_proof'],
      deliveryMode: json['delivery_mode'],
      userItemList: (json['user_item_list'] as List)
          .map((item) => UserItemList.fromJson(item))
          .toList(),
      address:
          json['address'] != null ? Address.fromJson(json['address']) : null,
    );
  }

  @override
  String toString() {
    return 'CompletedOrder(userName: $userName, userId: $userId, addressId: $addressId, deliveryDate: $deliveryDate, '
        'deliveryStaffId: $deliveryStaffId, deliveryProof: $deliveryProof, deliveryMode: $deliveryMode, '
        'userItemList: ${userItemList?.map((item) => item.toString()).toList()}, address: $address)';
  }
}

class Address {
  final dynamic address2;
  final dynamic landmark;
  final dynamic address;
  final dynamic latitude;
  final dynamic longitude;
  final dynamic addressId;
  final dynamic? city;

  Address({
    this.address2,
    this.landmark,
    this.address,
    this.latitude,
    this.longitude,
    this.addressId,
    this.city,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      address2: json['address2'],
      landmark: json['landmark'] ?? '',
      address: json['address'],
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      addressId: json['address_id'],
      city: json['city'],
    );
  }

  @override
  String toString() {
    return 'Address(address2: $address2, landmark: $landmark, address: $address, latitude: $latitude, longitude: $longitude, '
        'addressId: $addressId, city: $city)';
  }
}

class UserItemList {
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
  final dynamic additionalRemark;
  final dynamic orderType;
  final dynamic deliveryProof;
  final dynamic deliveryDate;
  final dynamic productImage;
  final dynamic reason;

  UserItemList({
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
    this.orderType,
    this.deliveryProof,
    this.deliveryDate,
    this.productImage,
    this.reason,
  });

  factory UserItemList.fromJson(Map<String, dynamic> json) {
    return UserItemList(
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
      orderType: json['order_type'],
      deliveryProof: json['delivery_proof'],
      deliveryDate: json['delivery_date'],
      productImage: json['product_image'],
      reason: json['reason'],
    );
  }

  @override
  String toString() {
    return 'UserItemList(productId: $productId, orderId: $orderId, shippingId: $shippingId, addressId: $addressId, fullName: $fullName, '
        'userId: $userId, orderNo: $orderNo, deliveryStaffId: $deliveryStaffId, totalAmount: $totalAmount, orderStatus: $orderStatus, '
        'itemStatus: $itemStatus, paymentType: $paymentType, qty: $qty, productUnit: $productUnit, productWeight: $productWeight, '
        'orderItemId: $orderItemId, productName: $productName, additionalRemark: $additionalRemark, orderType: $orderType, '
        'deliveryProof: $deliveryProof, deliveryDate: $deliveryDate, productImage: $productImage, reason: $reason)';
  }
}
