/// Domain models and JSON (de)serialization for Maison du Goût.
library;

enum MenuCategory { starters, mains, desserts, beverages, specials }

extension MenuCategoryX on MenuCategory {
  String get key => name;

  String get label {
    switch (this) {
      case MenuCategory.starters:
        return 'Starters';
      case MenuCategory.mains:
        return 'Main Course';
      case MenuCategory.desserts:
        return 'Desserts';
      case MenuCategory.beverages:
        return 'Beverages';
      case MenuCategory.specials:
        return "Chef's Specials";
    }
  }

  String get labelFr {
    switch (this) {
      case MenuCategory.starters:
        return 'Entrées';
      case MenuCategory.mains:
        return 'Plats';
      case MenuCategory.desserts:
        return 'Desserts';
      case MenuCategory.beverages:
        return 'Boissons';
      case MenuCategory.specials:
        return 'Spécialités du Chef';
    }
  }

  static MenuCategory fromKey(String value) =>
      MenuCategory.values.firstWhere((c) => c.name == value,
          orElse: () => MenuCategory.mains);
}

class MenuItem {
  final String id;
  final String name;
  final String nameFr;
  final String description;
  final String descriptionFr;
  final double price;
  final MenuCategory category;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final bool isPopular;
  final bool isRecommended;
  final bool isChefSpecial;
  final bool isVegetarian;
  final bool isVegan;
  final bool isGlutenFree;
  final bool isAvailable;
  final List<String> ingredients;
  final int calories;

  const MenuItem({
    required this.id,
    required this.name,
    this.nameFr = '',
    required this.description,
    this.descriptionFr = '',
    required this.price,
    required this.category,
    required this.imageUrl,
    this.rating = 4.5,
    this.reviewCount = 0,
    this.isPopular = false,
    this.isRecommended = false,
    this.isChefSpecial = false,
    this.isVegetarian = false,
    this.isVegan = false,
    this.isGlutenFree = false,
    this.isAvailable = true,
    this.ingredients = const [],
    this.calories = 0,
  });

  String displayName(bool french) =>
      french && nameFr.isNotEmpty ? nameFr : name;
  String displayDescription(bool french) =>
      french && descriptionFr.isNotEmpty ? descriptionFr : description;

  MenuItem copyWith({
    String? id,
    String? name,
    String? nameFr,
    String? description,
    String? descriptionFr,
    double? price,
    MenuCategory? category,
    String? imageUrl,
    double? rating,
    int? reviewCount,
    bool? isPopular,
    bool? isRecommended,
    bool? isChefSpecial,
    bool? isVegetarian,
    bool? isVegan,
    bool? isGlutenFree,
    bool? isAvailable,
    List<String>? ingredients,
    int? calories,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      nameFr: nameFr ?? this.nameFr,
      description: description ?? this.description,
      descriptionFr: descriptionFr ?? this.descriptionFr,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isPopular: isPopular ?? this.isPopular,
      isRecommended: isRecommended ?? this.isRecommended,
      isChefSpecial: isChefSpecial ?? this.isChefSpecial,
      isVegetarian: isVegetarian ?? this.isVegetarian,
      isVegan: isVegan ?? this.isVegan,
      isGlutenFree: isGlutenFree ?? this.isGlutenFree,
      isAvailable: isAvailable ?? this.isAvailable,
      ingredients: ingredients ?? this.ingredients,
      calories: calories ?? this.calories,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameFr': nameFr,
        'description': description,
        'descriptionFr': descriptionFr,
        'price': price,
        'category': category.key,
        'imageUrl': imageUrl,
        'rating': rating,
        'reviewCount': reviewCount,
        'isPopular': isPopular,
        'isRecommended': isRecommended,
        'isChefSpecial': isChefSpecial,
        'isVegetarian': isVegetarian,
        'isVegan': isVegan,
        'isGlutenFree': isGlutenFree,
        'isAvailable': isAvailable,
        'ingredients': ingredients,
        'calories': calories,
      };

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        nameFr: json['nameFr'] as String? ?? '',
        description: json['description'] as String? ?? '',
        descriptionFr: json['descriptionFr'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        category: MenuCategoryX.fromKey(json['category'] as String? ?? 'mains'),
        imageUrl: json['imageUrl'] as String? ?? '',
        rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
        isPopular: json['isPopular'] as bool? ?? false,
        isRecommended: json['isRecommended'] as bool? ?? false,
        isChefSpecial: json['isChefSpecial'] as bool? ?? false,
        isVegetarian: json['isVegetarian'] as bool? ?? false,
        isVegan: json['isVegan'] as bool? ?? false,
        isGlutenFree: json['isGlutenFree'] as bool? ?? false,
        isAvailable: json['isAvailable'] as bool? ?? true,
        ingredients: (json['ingredients'] as List?)?.map((e) => '$e').toList() ?? const [],
        calories: (json['calories'] as num?)?.toInt() ?? 0,
      );
}

class CartLine {
  final String itemId;
  final String name;
  final String nameFr;
  final double price;
  final String imageUrl;
  int quantity;

  CartLine({
    required this.itemId,
    required this.name,
    this.nameFr = '',
    required this.price,
    required this.imageUrl,
    this.quantity = 1,
  });

  String displayName(bool french) => french && nameFr.isNotEmpty ? nameFr : name;
  double get lineTotal => price * quantity;

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'name': name,
        'nameFr': nameFr,
        'price': price,
        'imageUrl': imageUrl,
        'quantity': quantity,
      };

  factory CartLine.fromJson(Map<String, dynamic> json) => CartLine(
        itemId: json['itemId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        nameFr: json['nameFr'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        imageUrl: json['imageUrl'] as String? ?? '',
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );
}

class Order {
  final String id;
  final String orderNumber;
  final String? userId;
  final String customerName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String postalCode;
  final String notes;
  final String fulfillment; // delivery | takeaway
  final String paymentMethod; // card | cash
  final List<CartLine> items;
  final double subtotal;
  final double discount;
  final String couponCode;
  final double deliveryFee;
  final double total;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Order({
    required this.id,
    required this.orderNumber,
    this.userId,
    required this.customerName,
    required this.email,
    required this.phone,
    this.address = '',
    this.city = '',
    this.postalCode = '',
    this.notes = '',
    required this.fulfillment,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    this.discount = 0,
    this.couponCode = '',
    this.deliveryFee = 0,
    required this.total,
    this.status = 'pending',
    required this.createdAt,
    required this.updatedAt,
  });

  /// Status flow for a delivery order.
  static const List<String> deliveryFlow = [
    'pending',
    'confirmed',
    'preparing',
    'out_for_delivery',
    'completed',
  ];

  /// Status flow for a takeaway order.
  static const List<String> takeawayFlow = [
    'pending',
    'confirmed',
    'preparing',
    'ready_for_pickup',
    'completed',
  ];

  List<String> get flow =>
      fulfillment == 'takeaway' ? takeawayFlow : deliveryFlow;

  int get progressIndex => flow.indexOf(status);

  bool get cancelled => status == 'cancelled';

  static String statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'preparing':
        return 'Preparing';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'ready_for_pickup':
        return 'Ready for Pickup';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  Order copyWith({String? status, DateTime? updatedAt}) => Order(
        id: id,
        orderNumber: orderNumber,
        userId: userId,
        customerName: customerName,
        email: email,
        phone: phone,
        address: address,
        city: city,
        postalCode: postalCode,
        notes: notes,
        fulfillment: fulfillment,
        paymentMethod: paymentMethod,
        items: items,
        subtotal: subtotal,
        discount: discount,
        couponCode: couponCode,
        deliveryFee: deliveryFee,
        total: total,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderNumber': orderNumber,
        'userId': userId,
        'customerName': customerName,
        'email': email,
        'phone': phone,
        'address': address,
        'city': city,
        'postalCode': postalCode,
        'notes': notes,
        'fulfillment': fulfillment,
        'paymentMethod': paymentMethod,
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal,
        'discount': discount,
        'couponCode': couponCode,
        'deliveryFee': deliveryFee,
        'total': total,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String? ?? '',
        orderNumber: json['orderNumber'] as String? ?? '',
        userId: json['userId'] as String?,
        customerName: json['customerName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        address: json['address'] as String? ?? '',
        city: json['city'] as String? ?? '',
        postalCode: json['postalCode'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        fulfillment: json['fulfillment'] as String? ?? 'delivery',
        paymentMethod: json['paymentMethod'] as String? ?? 'card',
        items: (json['items'] as List? ?? [])
            .map((e) => CartLine.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
        discount: (json['discount'] as num?)?.toDouble() ?? 0,
        couponCode: json['couponCode'] as String? ?? '',
        deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0,
        total: (json['total'] as num?)?.toDouble() ?? 0,
        status: json['status'] as String? ?? 'pending',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class Reservation {
  final String id;
  final String code;
  final String? userId;
  final String name;
  final String email;
  final String phone;
  final String date; // yyyy-MM-dd
  final String time; // HH:mm
  final int guests;
  final String seating; // indoor | outdoor
  final String notes;
  final String status; // pending | confirmed | cancelled
  final DateTime createdAt;

  const Reservation({
    required this.id,
    required this.code,
    this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.date,
    required this.time,
    required this.guests,
    required this.seating,
    this.notes = '',
    this.status = 'pending',
    required this.createdAt,
  });

  Reservation copyWith({String? status}) => Reservation(
        id: id,
        code: code,
        userId: userId,
        name: name,
        email: email,
        phone: phone,
        date: date,
        time: time,
        guests: guests,
        seating: seating,
        notes: notes,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'userId': userId,
        'name': name,
        'email': email,
        'phone': phone,
        'date': date,
        'time': time,
        'guests': guests,
        'seating': seating,
        'notes': notes,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Reservation.fromJson(Map<String, dynamic> json) => Reservation(
        id: json['id'] as String? ?? '',
        code: json['code'] as String? ?? '',
        userId: json['userId'] as String?,
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        date: json['date'] as String? ?? '',
        time: json['time'] as String? ?? '',
        guests: (json['guests'] as num?)?.toInt() ?? 2,
        seating: json['seating'] as String? ?? 'indoor',
        notes: json['notes'] as String? ?? '',
        status: json['status'] as String? ?? 'pending',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role; // customer | admin
  final String passwordHash;
  final String address;
  final String city;
  final String postalCode;
  final DateTime createdAt;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.role = 'customer',
    this.passwordHash = '',
    this.address = '',
    this.city = '',
    this.postalCode = '',
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    String? passwordHash,
    String? address,
    String? city,
    String? postalCode,
  }) =>
      AppUser(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        role: role,
        passwordHash: passwordHash ?? this.passwordHash,
        address: address ?? this.address,
        city: city ?? this.city,
        postalCode: postalCode ?? this.postalCode,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'passwordHash': passwordHash,
        'address': address,
        'city': city,
        'postalCode': postalCode,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        role: json['role'] as String? ?? 'customer',
        passwordHash: json['passwordHash'] as String? ?? '',
        address: json['address'] as String? ?? '',
        city: json['city'] as String? ?? '',
        postalCode: json['postalCode'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class Review {
  final String id;
  final String itemId;
  final String userId;
  final String userName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.itemId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemId': itemId,
        'userId': userId,
        'userName': userName,
        'rating': rating,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as String? ?? '',
        itemId: json['itemId'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
        userName: json['userName'] as String? ?? '',
        rating: (json['rating'] as num?)?.toInt() ?? 5,
        comment: json['comment'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class Coupon {
  final String code;
  final String type; // percent | fixed
  final double value;
  final double minOrder;
  final String description;
  final bool active;

  const Coupon({
    required this.code,
    required this.type,
    required this.value,
    this.minOrder = 0,
    this.description = '',
    this.active = true,
  });

  double discountFor(double subtotal) {
    if (!active || subtotal < minOrder) return 0;
    if (type == 'percent') return subtotal * value / 100;
    return value > subtotal ? subtotal : value;
  }

  Coupon copyWith({
    String? type,
    double? value,
    double? minOrder,
    String? description,
    bool? active,
  }) =>
      Coupon(
        code: code,
        type: type ?? this.type,
        value: value ?? this.value,
        minOrder: minOrder ?? this.minOrder,
        description: description ?? this.description,
        active: active ?? this.active,
      );

  Map<String, dynamic> toJson() => {
        'code': code,
        'type': type,
        'value': value,
        'minOrder': minOrder,
        'description': description,
        'active': active,
      };

  factory Coupon.fromJson(Map<String, dynamic> json) => Coupon(
        code: json['code'] as String? ?? '',
        type: json['type'] as String? ?? 'percent',
        value: (json['value'] as num?)?.toDouble() ?? 0,
        minOrder: (json['minOrder'] as num?)?.toDouble() ?? 0,
        description: json['description'] as String? ?? '',
        active: json['active'] as bool? ?? true,
      );
}

class ContactMessage {
  final String id;
  final String name;
  final String email;
  final String subject;
  final String message;
  final bool read;
  final DateTime createdAt;

  const ContactMessage({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
    this.read = false,
    required this.createdAt,
  });

  ContactMessage copyWith({bool? read}) => ContactMessage(
        id: id,
        name: name,
        email: email,
        subject: subject,
        message: message,
        read: read ?? this.read,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'subject': subject,
        'message': message,
        'read': read,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ContactMessage.fromJson(Map<String, dynamic> json) => ContactMessage(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        read: json['read'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// Simple exception used by the data layer for user-facing errors.
class AppException implements Exception {
  final String message;
  const AppException(this.message);
  @override
  String toString() => message;
}
