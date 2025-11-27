class APIConstants {
  static const String baseUrl =
      'https://unite.nativemilk.co.in/delivery_api/delivery_boy';
  static const String loginUrl = '$baseUrl/login';
  static const String verifyOTPUrl = '$baseUrl/verifyOtp';
  static const String collectUrl = '$baseUrl/collection';
  static const String orderCollectionUrl = '$baseUrl/ordercollection';
  static const String orderListUrl = '$baseUrl/orderlist';
  static const String orderDeliveredUrl = '$baseUrl/delivered';
  static const String orderUnDeliveredReasonUrl = '$baseUrl/undeliveryreason';
  static const String completedOrderUrl = '$baseUrl/completedorder';
  static const String orderSequenceUrl = '$baseUrl/seqlist';
  static const String userOrderDetailUrl = '$baseUrl/userorderdetail';
  static const String adminDashboardUrl = '$baseUrl/adminDashboard';

  // Add more API endpoints as needed
}
