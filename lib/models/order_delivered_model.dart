class OrderDeliveredModel {
  final String authToken;
  final String deliveryBoyId;
  final String userId;
  final String addressId;
  final String deliveryDate;
  final String distance;
  final List<OrderDetail> orderDetail;
  final String driverLat;
  final String driverLong;
  final String proofImage;
  final String paymentCollectType;
  final String paymentType;
  final String imgLatitude;
  final String imgLongitude;
  final String imgTime;

  OrderDeliveredModel({
    required this.authToken,
    required this.deliveryBoyId,
    required this.userId,
    required this.addressId,
    required this.deliveryDate,
    required this.distance,
    required this.orderDetail,
    required this.driverLat,
    required this.driverLong,
    required this.proofImage,
    required this.paymentCollectType,
    required this.paymentType,
    required this.imgLatitude,
    required this.imgLongitude,
    required this.imgTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'auth_token': authToken,
      'delivery_boy_id': deliveryBoyId,
      'user_id': userId,
      'address_id': addressId,
      'delivery_date': deliveryDate,
      'distance': distance,
      'order_detail': orderDetail.map((e) => e.toJson()).toList(),
      'driver_lat': driverLat,
      'driver_long': driverLong,
      'proof_image': proofImage,
      'payment_collect_type': paymentCollectType,
      'payment_type': paymentType,
      'img_latitude': imgLatitude,
      'img_longitude': imgLongitude,
      'img_time': imgTime,
    };
  }
}

class OrderDetail {
  final String orderId;
  final List<OrderItem> orderItems;
  final String orderType;

  OrderDetail({
    required this.orderId,
    required this.orderItems,
    required this.orderType,
  });

  Map<String, dynamic> toJson() {
    return {
      'order_id': orderId,
      'order_items': orderItems.map((e) => e.toJson()).toList(),
      'order_type': orderType,
    };
  }
}

class OrderItem {
  final String deliveryType;
  final String orderItemId;
  final String orderQty;
  final String reason;

  OrderItem({
    required this.deliveryType,
    required this.orderItemId,
    required this.orderQty,
    required this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'delivery_type': deliveryType,
      'order_item_id': orderItemId,
      'order_qty': orderQty,
      'reason': reason,
    };
  }
}
