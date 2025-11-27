class AdminDashboardResponse {
  final String success;
  final List<ChildData> child;
  final String text;

  AdminDashboardResponse({
    required this.success,
    required this.child,
    required this.text,
  });

  // Factory method to create a SupervisorResponse object from a JSON map
  factory AdminDashboardResponse.fromJson(Map<String, dynamic> json) {
    return AdminDashboardResponse(
      success: json['success'] ?? '0',
      child: (json['Child'] as List<dynamic>)
          .map((item) => ChildData.fromJson(item))
          .toList(),
      text: json['text'] ?? '',
    );
  }

  @override
  String toString() {
    return 'AdminDashboardResponse(success: $success, text: $text, child: $child)';
  }
}

class ChildData {
  final String dbId;
  final String name;
  final String routeName;
  final int collectionOrder;
  final double distance;
  final String totalNormalMilkOrder;
  final String totalPendingNormalMilkOrder;
  final String otp;

  ChildData({
    required this.dbId,
    required this.name,
    required this.routeName,
    required this.collectionOrder,
    required this.distance,
    required this.totalNormalMilkOrder,
    required this.totalPendingNormalMilkOrder,
    required this.otp,
  });

  // Factory method to create a childData object from a JSON map
  factory ChildData.fromJson(Map<String, dynamic> json) {
    return ChildData(
        dbId: json['db_id'] ?? '',
        name: json['name'] ?? '',
        routeName: json['route_name'] ?? '',
        collectionOrder: json['collection_order'] ?? 0,
        distance: (json['distane'] ?? 0).toDouble(),
        totalNormalMilkOrder: json['total_normal_milk_order'] ?? 'NA',
        totalPendingNormalMilkOrder:
            json['total_pending_normal_milk_order']?.toString() ?? '0',
        otp: json['otp'] ?? 'NA');
  }

  // Method to convert a childData object to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'db_id': dbId,
      'name': name,
      'route_name': routeName,
      'collection_order': collectionOrder,
      'distane': distance,
      'total_normal_milk_order': totalNormalMilkOrder,
      'total_pending_normal_milk_order': totalPendingNormalMilkOrder,
      "otp": otp,
    };
  }

  @override
  String toString() {
    return 'ChildData(dbId: $dbId, name: $name, routeName: $routeName, collectionOrder: $collectionOrder, distance: $distance, totalNormalMilkOrder: $totalNormalMilkOrder, totalPendingNormalMilkOrder: $totalPendingNormalMilkOrder, otp:$otp)';
  }
}
