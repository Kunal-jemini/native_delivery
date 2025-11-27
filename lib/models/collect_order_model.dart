class ProductInfo {
  final String productName;
  final dynamic productWeight;
  final dynamic productUnit;
  final dynamic quantity;

  ProductInfo({
    required this.productName,
    required this.productWeight,
    required this.productUnit,
    required this.quantity,
  });

  factory ProductInfo.fromJson(Map<String, dynamic> json) {
    return ProductInfo(
      productName: json['product_name'],
      productWeight: json['product_weight'],
      productUnit: json['product_unit'],
      quantity: json['qunatity'],
    );
  }

  // Add the toJson method
  Map<String, dynamic> toJson() {
    return {
      'product_name': productName,
      'product_weight': productWeight,
      'product_unit': productUnit,
      'qunatity': quantity,
    };
  }
}

class Product {
  final String productName;
  final List<ProductInfo> productInfo;
  final String productImage;

  Product({
    required this.productName,
    required this.productInfo,
    required this.productImage,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    var list = json['product_info'] as List;
    List<ProductInfo> productList =
        list.map((i) => ProductInfo.fromJson(i)).toList();

    return Product(
      productName: json['product_name'],
      productInfo: productList,
      productImage: json['product_image'],
    );
  }

  // Add the toJson method
  Map<String, dynamic> toJson() {
    return {
      'product_name': productName,
      'product_info': productInfo.map((info) => info.toJson()).toList(),
      'product_image': productImage,
    };
  }
}

class CollectOrderResponse {
  final dynamic success;
  final dynamic todayTotalOrder;
  final dynamic todayTotalPendingOrder;
  final dynamic collectionOrder;
  final List<Product> productList;

  CollectOrderResponse({
    required this.success,
    required this.todayTotalOrder,
    required this.todayTotalPendingOrder,
    required this.collectionOrder,
    required this.productList,
  });

  factory CollectOrderResponse.fromJson(Map<String, dynamic> json) {
    var list = json['product_list'] as List;
    List<Product> products = list.map((i) => Product.fromJson(i)).toList();

    return CollectOrderResponse(
      success: json['success'],
      todayTotalOrder: json['today_total_order'],
      todayTotalPendingOrder: json['today_total_pending_order'],
      collectionOrder: json['collection_order'],
      productList: products,
    );
  }

  // Add the toJson method
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'today_total_order': todayTotalOrder,
      'today_total_pending_order': todayTotalPendingOrder,
      'collection_order': collectionOrder,
      'product_list': productList.map((product) => product.toJson()).toList(),
    };
  }
}
