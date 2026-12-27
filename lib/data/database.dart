import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'seed.dart';

/// Persistent local backend for Maison du Goût.
///
/// All collections (users, menu, orders, reservations, reviews, coupons,
/// messages, newsletter, favorites, cart) are stored as JSON in browser
/// storage (localStorage on web) through [SharedPreferences]. Every screen
/// talks to this class through the providers in `lib/state`, so the storage
/// layer can be replaced with a remote backend without touching the UI.
class LocalDatabase {
  static const String _p = 'mdg_v1_';

  late SharedPreferences _prefs;

  List<AppUser> users = [];
  List<MenuItem> menu = [];
  List<Order> orders = [];
  List<Reservation> reservations = [];
  List<Review> reviews = [];
  List<Coupon> coupons = [];
  List<ContactMessage> messages = [];
  List<String> newsletter = [];
  Map<String, List<String>> favorites = {};
  List<CartLine> cart = [];
  String? _sessionUserId;

  AppUser? get currentUser {
    final id = _sessionUserId;
    if (id == null) return null;
    for (final u in users) {
      if (u.id == id) return u;
    }
    return null;
  }

  String userKey(AppUser? user) => user?.id ?? 'guest';

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final firstRun = !_prefs.containsKey('${_p}users');

    users = _readList('users', AppUser.fromJson);
    menu = _readList('menu', MenuItem.fromJson);
    orders = _readList('orders', Order.fromJson);
    reservations = _readList('reservations', Reservation.fromJson);
    reviews = _readList('reviews', Review.fromJson);
    coupons = _readList('coupons', Coupon.fromJson);
    messages = _readList('messages', ContactMessage.fromJson);
    newsletter = (_readListRaw('newsletter')).map((e) => '$e').toList();
    _sessionUserId = _prefs.getString('${_p}session');
    cart = _readList('cart', CartLine.fromJson, rawKey: true);

    final favRaw = _prefs.getString('${_p}favorites');
    if (favRaw != null) {
      try {
        final decoded = jsonDecode(favRaw) as Map<String, dynamic>;
        favorites = decoded.map((k, v) => MapEntry(k, (v as List).map((e) => '$e').toList()));
      } catch (_) {
        favorites = {};
      }
    }

    if (firstRun) {
      await _seed();
    }
  }

  // ---------------------------------------------------------------- helpers

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) fromJson, {bool rawKey = false}) {
    final raw = _prefs.getString(rawKey ? '${_p}$key' : '${_p}$key');
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  List<dynamic> _readListRaw(String key) {
    final raw = _prefs.getString('${_p}$key');
    if (raw == null) return [];
    try {
      return jsonDecode(raw) as List;
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> data) async {
    await _prefs.setString('${_p}$key', jsonEncode(data));
  }

  static String _hash(String password) =>
      sha256.convert(utf8.encode('mdg::salt::$password')).toString();

  static String _newId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}';

  Future<void> _seed() async {
    final admin = AppUser(
      id: 'usr_admin',
      name: 'Laurent Moreau',
      email: 'admin@maisondugout.fr',
      phone: '+33 1 42 60 18 18',
      role: 'admin',
      passwordHash: _hash('Admin123'),
      createdAt: DateTime.now().subtract(const Duration(days: 300)),
    );
    final customer = AppUser(
      id: 'usr_demo',
      name: 'Camille Laurent',
      email: 'camille@example.com',
      phone: '+33 6 12 34 56 78',
      role: 'customer',
      passwordHash: _hash('Camille123'),
      address: '12 Rue de Rivoli',
      city: 'Paris',
      postalCode: '75004',
      createdAt: DateTime.now().subtract(const Duration(days: 40)),
    );
    users = [admin, customer];
    menu = Seed.menuItems();
    coupons = List.of(Seed.coupons);
    orders = Seed.demoOrderJson().map(Order.fromJson).toList();
    reservations = Seed.demoReservationJson().map(Reservation.fromJson).toList();
    reviews = Seed.demoReviewJson().map(Review.fromJson).toList();
    newsletter = ['camille@example.com', 'julien@example.com'];
    favorites = {
      'usr_demo': ['m2', 'd1', 'c1'],
    };
    messages = [
      ContactMessage(
        id: 'msg_seed_1',
        name: 'Amélie Rousseau',
        email: 'amelie@example.com',
        subject: 'Private event enquiry',
        message: 'Hello, I would like to organise a birthday dinner for 14 guests in the private salon. Could you send us the menus?',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    await _persistAll();
  }

  Future<void> _persistAll() async {
    await _saveUsers();
    await _saveMenu();
    await _saveOrders();
    await _saveReservations();
    await _saveReviews();
    await _saveCoupons();
    await _saveMessages();
    await _saveNewsletter();
    await _saveFavorites();
  }

  Future<void> saveCart(List<CartLine> lines) async {
    cart = lines;
    await _saveList('cart', lines.map((e) => e.toJson()).toList());
  }

  Future<void> _saveUsers() => _saveList('users', users.map((e) => e.toJson()).toList());
  Future<void> _saveMenu() => _saveList('menu', menu.map((e) => e.toJson()).toList());
  Future<void> _saveOrders() => _saveList('orders', orders.map((e) => e.toJson()).toList());
  Future<void> _saveReservations() =>
      _saveList('reservations', reservations.map((e) => e.toJson()).toList());
  Future<void> _saveReviews() => _saveList('reviews', reviews.map((e) => e.toJson()).toList());
  Future<void> _saveCoupons() => _saveList('coupons', coupons.map((e) => e.toJson()).toList());
  Future<void> _saveMessages() => _saveList('messages', messages.map((e) => e.toJson()).toList());
  Future<void> _saveNewsletter() => _prefs.setString('${_p}newsletter', jsonEncode(newsletter));
  Future<void> _saveFavorites() => _prefs.setString('${_p}favorites', jsonEncode(favorites));

  // ------------------------------------------------------------------- AUTH

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (users.any((u) => u.email.toLowerCase() == normalized)) {
      throw const AppException('An account with this email already exists.');
    }
    final user = AppUser(
      id: _newId('usr'),
      name: name.trim(),
      email: normalized,
      phone: phone.trim(),
      passwordHash: _hash(password),
      createdAt: DateTime.now(),
    );
    users = [...users, user];
    _sessionUserId = user.id;
    await _saveUsers();
    await _prefs.setString('${_p}session', user.id);
    return user;
  }

  Future<AppUser> signIn({required String email, required String password}) async {
    final normalized = email.trim().toLowerCase();
    AppUser? found;
    for (final u in users) {
      if (u.email.toLowerCase() == normalized) found = u;
    }
    if (found == null || found.passwordHash != _hash(password)) {
      throw const AppException('Invalid email or password.');
    }
    _sessionUserId = found.id;
    await _prefs.setString('${_p}session', found.id);
    return found;
  }

  Future<void> signOut() async {
    _sessionUserId = null;
    await _prefs.remove('${_p}session');
  }

  Future<bool> emailExists(String email) async {
    final normalized = email.trim().toLowerCase();
    return users.any((u) => u.email.toLowerCase() == normalized);
  }

  Future<AppUser> resetPassword({required String email, required String newPassword}) async {
    final normalized = email.trim().toLowerCase();
    final index = users.indexWhere((u) => u.email.toLowerCase() == normalized);
    if (index < 0) throw const AppException('No account found with this email.');
    final updated = users[index].copyWith(passwordHash: _hash(newPassword));
    users[index] = updated;
    await _saveUsers();
    return updated;
  }

  Future<AppUser> updateUser(AppUser user) async {
    final index = users.indexWhere((u) => u.id == user.id);
    if (index < 0) return user;
    users[index] = user;
    await _saveUsers();
    return user;
  }

  // ------------------------------------------------------------------- MENU

  Future<void> addMenuItem(MenuItem item) async {
    menu = [...menu, item];
    await _saveMenu();
  }

  Future<void> updateMenuItem(MenuItem item) async {
    menu = menu.map((m) => m.id == item.id ? item : m).toList();
    await _saveMenu();
  }

  Future<void> deleteMenuItem(String id) async {
    menu = menu.where((m) => m.id != id).toList();
    await _saveMenu();
  }

  Future<void> saveAllMenu(List<MenuItem> items) async {
    menu = items;
    await _saveMenu();
  }

  // ------------------------------------------------------------------ REVIEWS

  Future<void> addReview(Review review) async {
    reviews = [review, ...reviews];
    await _saveReviews();
  }

  // ------------------------------------------------------------------- ORDERS

  Future<void> addOrder(Order order) async {
    orders = [...orders, order];
    await _saveOrders();
  }

  Future<void> updateOrder(Order updated) async {
    orders = orders.map((o) => o.id == updated.id ? updated : o).toList();
    await _saveOrders();
  }

  // ------------------------------------------------------------- RESERVATIONS

  Future<void> addReservation(Reservation r) async {
    reservations = [...reservations, r];
    await _saveReservations();
  }

  Future<void> updateReservation(Reservation r) async {
    reservations = reservations.map((e) => e.id == r.id ? r : e).toList();
    await _saveReservations();
  }

  // ----------------------------------------------------------------- COUPONS

  Future<void> addCoupon(Coupon c) async {
    coupons = [
      ...coupons.where((e) => e.code.toUpperCase() != c.code.toUpperCase()),
      c,
    ];
    await _saveCoupons();
  }

  Future<void> deleteCoupon(String code) async {
    coupons = coupons.where((e) => e.code.toUpperCase() != code.toUpperCase()).toList();
    await _saveCoupons();
  }

  Coupon? findCoupon(String code) {
    final normalized = code.trim().toUpperCase();
    for (final c in coupons) {
      if (c.code.toUpperCase() == normalized) return c;
    }
    return null;
  }

  // ---------------------------------------------------------------- FAVORITES

  Future<void> toggleFavorite(String key, String itemId) async {
    final list = List<String>.from(favorites[key] ?? const []);
    if (list.contains(itemId)) {
      list.remove(itemId);
    } else {
      list.add(itemId);
    }
    favorites = {...favorites, key: list};
    await _saveFavorites();
  }

  // ---------------------------------------------------------------- MESSAGES

  Future<void> addMessage(ContactMessage m) async {
    messages = [m, ...messages];
    await _saveMessages();
  }

  Future<void> markMessageRead(String id) async {
    messages = messages.map((m) => m.id == id ? m.copyWith(read: true) : m).toList();
    await _saveMessages();
  }

  Future<void> deleteMessage(String id) async {
    messages = messages.where((m) => m.id != id).toList();
    await _saveMessages();
  }

  // --------------------------------------------------------------- NEWSLETTER

  Future<bool> subscribeNewsletter(String email) async {
    final normalized = email.trim().toLowerCase();
    if (newsletter.contains(normalized)) return false;
    newsletter = [...newsletter, normalized];
    await _saveNewsletter();
    return true;
  }

  // ----------------------------------------------------------------- HELPERS

  static String newId(String prefix) => _newId(prefix);

  static String hashPassword(String password) => _hash(password);

  String generateOrderNumber() {
    final d = DateTime.now();
    final code = '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    final suffix = (1000 + (orders.length * 7 + d.millisecond) % 9000).toString();
    return 'MDG-$code-$suffix';
  }

  String generateReservationCode() {
    final n = 1050 + reservations.length;
    return 'MDG-R-$n';
  }
}
