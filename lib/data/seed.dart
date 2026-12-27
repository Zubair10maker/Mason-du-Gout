import 'models.dart';

/// Unsplash image helper (all URLs verified).
String uImg(String id, {int w = 900}) =>
    'https://images.unsplash.com/photo-$id?auto=format&fit=crop&w=$w&q=80';

/// Restaurant facts shared across the site.
class RestaurantInfo {
  RestaurantInfo._();
  static const String name = 'Maison du Goût';
  static const String tagline = 'Where Every Bite Tells a Story.';
  static const String address = '18 Rue Saint-Honoré, 75001 Paris, France';
  static const String phone = '+33 1 42 60 18 18';
  static const String phoneRaw = '+33142601818';
  static const String whatsapp = '33612345678';
  static const String email = 'reservations@maisondugout.fr';
  static const String instagram = 'https://www.instagram.com/maisondugout';
  static const String facebook = 'https://www.facebook.com/maisondugout';
  static const String mapUrl =
      'https://www.google.com/maps/search/?api=1&query=18+Rue+Saint-Honor%C3%A9+75001+Paris';
  static const String mapEmbedUrl =
      'https://www.google.com/maps?q=18+Rue+Saint-Honor%C3%A9+75001+Paris&output=embed';
  static const String heroImage =
      'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=1900&q=80';
  static const String storyImage = 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=1300&q=80';
  static const String chefSpecialImage = 'https://images.unsplash.com/photo-1551218808-94e220e084d2?auto=format&fit=crop&w=1200&q=80';
  static const String chefSpecialImage2 = 'https://images.unsplash.com/photo-1550966871-3ed3cdb5ed0c?auto=format&fit=crop&w=1000&q=80';
}

class Seed {
  Seed._();

  static List<MenuItem> menuItems() {
    return [
      // ---------------- STARTERS ----------------
      MenuItem(
        id: 's1',
        name: "Soupe à l'Oignon Gratinée",
        nameFr: "Soupe à l'Oignon Gratinée",
        description:
            'Slow-caramelised onions in a rich beef broth, topped with sourdough and bubbling Gruyère.',
        descriptionFr:
            'Oignons lentement caramélisés dans un bouillon de bœuf riche, croûtons au levain et Gruyère gratiné.',
        price: 14,
        category: MenuCategory.starters,
        imageUrl: uImg('1547592166-23ac45744acd'),
        rating: 4.8,
        reviewCount: 214,
        isPopular: true,
        isRecommended: true,
        isVegetarian: true,
        ingredients: const ['Yellow onions', 'Beef broth', 'Gruyère cheese', 'Sourdough croutons', 'Fresh thyme'],
        calories: 420,
      ),
      MenuItem(
        id: 's2',
        name: 'Escargots de Bourgogne',
        nameFr: 'Escargots de Bourgogne',
        description: 'Tender Burgundy snails baked in a classic garlic, parsley and shallot butter.',
        descriptionFr: 'Escargots de Bourgogne fondants, cuits au beurre persillé à l\'ail et à l\'échalote.',
        price: 18.5,
        category: MenuCategory.starters,
        imageUrl: uImg('1572695157366-5e585ab2b69f'),
        rating: 4.7,
        reviewCount: 128,
        isGlutenFree: true,
        ingredients: const ['Burgundy snails', 'Garlic butter', 'Parsley', 'Shallots', 'Sea salt'],
        calories: 310,
      ),
      MenuItem(
        id: 's3',
        name: 'Salade Niçoise',
        nameFr: 'Salade Niçoise',
        description: 'Line-caught tuna, green beans, olives, quail eggs and tomatoes with an anchovy vinaigrette.',
        descriptionFr: 'Thon, haricots verts, olives, œufs de caille et tomates, vinaigrette aux anchois.',
        price: 16,
        category: MenuCategory.starters,
        imageUrl: uImg('1512621776951-a57141f2eefd'),
        rating: 4.6,
        reviewCount: 96,
        isGlutenFree: true,
        ingredients: const ['Tuna', 'Green beans', 'Niçoise olives', 'Quail eggs', 'Cherry tomatoes', 'Anchovy vinaigrette'],
        calories: 340,
      ),
      MenuItem(
        id: 's4',
        name: 'Tartare de Saumon',
        nameFr: 'Tartare de Saumon',
        description: 'Hand-cut salmon with avocado, citrus, dill and capers, served with toasted brioche.',
        descriptionFr: 'Saumon coupé au couteau, avocat, agrumes, aneth et câpres, brioche toastée.',
        price: 19,
        category: MenuCategory.starters,
        imageUrl: uImg('1467003909585-2f8a72700288'),
        rating: 4.9,
        reviewCount: 142,
        isPopular: true,
        ingredients: const ['Atlantic salmon', 'Avocado', 'Lemon', 'Dill', 'Capers', 'Brioche'],
        calories: 380,
      ),
      MenuItem(
        id: 's5',
        name: 'Velouté de Potimarron',
        nameFr: 'Velouté de Potimarron',
        description: 'Silky roasted squash velouté with coconut cream, toasted seeds and sage oil.',
        descriptionFr: 'Velouté onctueux de courge rôtie, crème de coco, graines torréfiées et huile de sauge.',
        price: 12.5,
        category: MenuCategory.starters,
        imageUrl: uImg('1476718406336-bb5a9690ee2a'),
        rating: 4.5,
        reviewCount: 71,
        isVegetarian: true,
        isVegan: true,
        isGlutenFree: true,
        ingredients: const ['Roasted squash', 'Coconut cream', 'Pumpkin seeds', 'Sage', 'Nutmeg'],
        calories: 260,
      ),
      MenuItem(
        id: 's6',
        name: 'Burrata & Tomates Anciennes',
        nameFr: 'Burrata & Tomates Anciennes',
        description: 'Creamy Puglian burrata with heirloom tomatoes, basil oil and aged balsamic.',
        descriptionFr: 'Burrata crémeuse, tomates anciennes, huile de basilic et balsamique vieilli.',
        price: 17,
        category: MenuCategory.starters,
        imageUrl: uImg('1546069901-ba9599a7e63c'),
        rating: 4.8,
        reviewCount: 110,
        isRecommended: true,
        isVegetarian: true,
        isGlutenFree: true,
        ingredients: const ['Burrata', 'Heirloom tomatoes', 'Basil', 'Aged balsamic', 'Olive oil'],
        calories: 330,
      ),

      // ---------------- MAINS ----------------
      MenuItem(
        id: 'm1',
        name: 'Bœuf Bourguignon',
        nameFr: 'Bœuf Bourguignon',
        description: 'Grass-fed beef slow-braised in red Burgundy with pearl onions, mushrooms and carrots.',
        descriptionFr: 'Bœuf fondant mijoté au vin rouge de Bourgogne, oignons grelots, champignons et carottes.',
        price: 32,
        category: MenuCategory.mains,
        imageUrl: uImg('1533777857889-4be7c70b33f7'),
        rating: 4.9,
        reviewCount: 286,
        isPopular: true,
        isRecommended: true,
        ingredients: const ['Beef chuck', 'Red Burgundy wine', 'Pearl onions', 'Button mushrooms', 'Carrots', 'Lardons'],
        calories: 610,
      ),
      MenuItem(
        id: 'm2',
        name: 'Filet de Bœuf Rossini',
        nameFr: 'Filet de Bœuf Rossini',
        description: 'Charolais beef tenderloin, seared foie gras, brioche croûton and black truffle Périgueux sauce.',
        descriptionFr: 'Filet de bœuf Charolais, foie gras poêlé, croûton brioché et sauce Périgueux à la truffe.',
        price: 48,
        category: MenuCategory.mains,
        imageUrl: uImg('1600891964092-4316c288032e'),
        rating: 4.9,
        reviewCount: 198,
        isPopular: true,
        isRecommended: true,
        ingredients: const ['Beef tenderloin', 'Foie gras', 'Brioche', 'Black truffle', 'Madeira', 'Beef jus'],
        calories: 780,
      ),
      MenuItem(
        id: 'm3',
        name: "Canard à l'Orange",
        nameFr: "Canard à l'Orange",
        description: 'Crisp-skinned duck breast with bitter orange, honey and star anise glaze.',
        descriptionFr: 'Magret de canard croustillant, glaçage à l\'orange amère, miel et anis étoilé.',
        price: 34,
        category: MenuCategory.mains,
        imageUrl: uImg('1544025162-d76694265947'),
        rating: 4.7,
        reviewCount: 154,
        isPopular: true,
        isGlutenFree: true,
        ingredients: const ['Duck breast', 'Bitter oranges', 'Honey', 'Star anise', 'Duck jus'],
        calories: 590,
      ),
      MenuItem(
        id: 'm4',
        name: 'Saumon Rôti aux Herbes',
        nameFr: 'Saumon Rôti aux Herbes',
        description: 'Atlantic salmon with a herb crust, beurre blanc and green asparagus.',
        descriptionFr: 'Saumon de l\'Atlantique en croûte d\'herbes, beurre blanc et asperges vertes.',
        price: 29,
        category: MenuCategory.mains,
        imageUrl: uImg('1519708227418-c8fd9a32b7a2'),
        rating: 4.8,
        reviewCount: 167,
        isRecommended: true,
        isGlutenFree: true,
        ingredients: const ['Atlantic salmon', 'Parsley', 'Tarragon', 'Asparagus', 'Beurre blanc', 'Lemon'],
        calories: 520,
      ),
      MenuItem(
        id: 'm5',
        name: 'Coq au Vin',
        nameFr: 'Coq au Vin',
        description: 'Free-range chicken braised in red wine with lardons, mushrooms and baby garlic.',
        descriptionFr: 'Poulet fermier mijoté au vin rouge, lardons, champignons et gousses d\'ail confites.',
        price: 28,
        category: MenuCategory.mains,
        imageUrl: uImg('1598103442097-8b74394b95c6'),
        rating: 4.6,
        reviewCount: 129,
        ingredients: const ['Free-range chicken', 'Red wine', 'Lardons', 'Mushrooms', 'Garlic', 'Thyme'],
        calories: 560,
      ),
      MenuItem(
        id: 'm6',
        name: 'Ratatouille Provençale',
        nameFr: 'Ratatouille Provençale',
        description: 'Slow-cooked aubergine, courgette, peppers and tomatoes with herbes de Provence.',
        descriptionFr: 'Aubergine, courgette, poivrons et tomates confits aux herbes de Provence.',
        price: 22,
        category: MenuCategory.mains,
        imageUrl: uImg('1572453800999-e8d2d1589b7c'),
        rating: 4.5,
        reviewCount: 88,
        isVegetarian: true,
        isVegan: true,
        isGlutenFree: true,
        ingredients: const ['Aubergine', 'Courgette', 'Red pepper', 'Tomatoes', 'Herbes de Provence', 'Olive oil'],
        calories: 290,
      ),
      MenuItem(
        id: 'm7',
        name: 'Tagliatelle aux Truffes',
        nameFr: 'Tagliatelle aux Truffes',
        description: 'House-made tagliatelle tossed in black truffle cream with 24-month Parmigiano.',
        descriptionFr: 'Tagliatelle maison à la crème de truffe noire et Parmigiano affiné 24 mois.',
        price: 31,
        category: MenuCategory.mains,
        imageUrl: uImg('1621996346565-e3dbc646d9a9'),
        rating: 4.8,
        reviewCount: 176,
        isPopular: true,
        isRecommended: true,
        isVegetarian: true,
        ingredients: const ['Fresh tagliatelle', 'Black truffle', 'Parmigiano Reggiano', 'Cream', 'Sea salt'],
        calories: 640,
      ),
      MenuItem(
        id: 'm8',
        name: 'Risotto aux Champignons',
        nameFr: 'Risotto aux Champignons',
        description: 'Carnaroli risotto with wild mushrooms, aged Comté and truffle oil.',
        descriptionFr: 'Risotto Carnaroli aux champignons sauvages, Comté affiné et huile de truffe.',
        price: 26,
        category: MenuCategory.mains,
        imageUrl: uImg('1476124369491-e7addf5db371'),
        rating: 4.6,
        reviewCount: 102,
        isVegetarian: true,
        isGlutenFree: true,
        ingredients: const ['Carnaroli rice', 'Wild mushrooms', 'Comté cheese', 'Shallots', 'Truffle oil'],
        calories: 540,
      ),

      // ---------------- DESSERTS ----------------
      MenuItem(
        id: 'd1',
        name: 'Crème Brûlée à la Vanille',
        nameFr: 'Crème Brûlée à la Vanille',
        description: 'Madagascar vanilla custard under a crackling caramelised sugar crust.',
        descriptionFr: 'Crème onctueuse à la vanille de Madagascar sous une fine croûte de caramel craquante.',
        price: 11,
        category: MenuCategory.desserts,
        imageUrl: uImg('1470124182917-cc6e71b22ecc'),
        rating: 4.9,
        reviewCount: 301,
        isPopular: true,
        isRecommended: true,
        isVegetarian: true,
        isGlutenFree: true,
        ingredients: const ['Egg yolks', 'Cream', 'Madagascar vanilla', 'Cane sugar'],
        calories: 410,
      ),
      MenuItem(
        id: 'd2',
        name: 'Tarte Tatin',
        nameFr: 'Tarte Tatin',
        description: 'Caramelised apples on flaky puff pastry with crème fraîche.',
        descriptionFr: 'Pommes caramélisées sur pâte feuilletée, servie avec une crème fraîche.',
        price: 12,
        category: MenuCategory.desserts,
        imageUrl: uImg('1488477181946-6428a0291777'),
        rating: 4.7,
        reviewCount: 123,
        isVegetarian: true,
        ingredients: const ['Golden apples', 'Puff pastry', 'Butter', 'Caramel', 'Crème fraîche'],
        calories: 450,
      ),
      MenuItem(
        id: 'd3',
        name: 'Macarons Maison (6 pcs)',
        nameFr: 'Macarons Maison (6 pièces)',
        description: 'Six delicate macarons in seasonal flavours: pistachio, rose, vanilla, raspberry, caramel and chocolate.',
        descriptionFr: 'Six macarons délicats aux saveurs de saison : pistache, rose, vanille, framboise, caramel et chocolat.',
        price: 10.5,
        category: MenuCategory.desserts,
        imageUrl: uImg('1569864358642-9d1684040f43'),
        rating: 4.8,
        reviewCount: 215,
        isRecommended: true,
        isVegetarian: true,
        isGlutenFree: true,
        ingredients: const ['Almond flour', 'Egg whites', 'Sugar', 'Pistachio', 'Rose', 'Raspberry', 'Dark chocolate'],
        calories: 280,
      ),
      MenuItem(
        id: 'd4',
        name: 'Mousse au Chocolat',
        nameFr: 'Mousse au Chocolat',
        description: 'Airy 70% Valrhona chocolate mousse with a sea-salt cocoa nib tuile.',
        descriptionFr: 'Mousse aérienne au chocolat Valrhona 70 % et tuile cacao-fleur de sel.',
        price: 10,
        category: MenuCategory.desserts,
        imageUrl: uImg('1541783245831-57d6fb0926d3'),
        rating: 4.6,
        reviewCount: 97,
        isVegetarian: true,
        isGlutenFree: true,
        ingredients: const ['Valrhona chocolate', 'Eggs', 'Cream', 'Cocoa nibs', 'Fleur de sel'],
        calories: 390,
      ),
      MenuItem(
        id: 'd5',
        name: 'Profiteroles au Chocolat',
        nameFr: 'Profiteroles au Chocolat',
        description: 'Choux pastry filled with vanilla ice cream, warm chocolate sauce and toasted almonds.',
        descriptionFr: 'Choux garnis de glace vanille, sauce chocolat chaude et amandes torréfiées.',
        price: 12.5,
        category: MenuCategory.desserts,
        imageUrl: uImg('1551024506-0bccd828d307'),
        rating: 4.7,
        reviewCount: 118,
        isVegetarian: true,
        ingredients: const ['Choux pastry', 'Vanilla ice cream', 'Dark chocolate sauce', 'Toasted almonds'],
        calories: 480,
      ),

      // ---------------- BEVERAGES ----------------
      MenuItem(
        id: 'b1',
        name: 'Bordeaux Rouge (Glass)',
        nameFr: 'Bordeaux Rouge (verre)',
        description: 'A structured Left Bank blend with blackcurrant, cedar and velvety tannins.',
        descriptionFr: 'Assemblage de la rive gauche : cassis, cèdre et tanins veloutés.',
        price: 14,
        category: MenuCategory.beverages,
        imageUrl: uImg('1510812431401-41d2bd2722f3'),
        rating: 4.8,
        reviewCount: 88,
        isRecommended: true,
        isVegan: true,
        isGlutenFree: true,
        ingredients: const ['Cabernet Sauvignon', 'Merlot', 'Cabernet Franc'],
        calories: 125,
      ),
      MenuItem(
        id: 'b2',
        name: 'Champagne Brut (Glass)',
        nameFr: 'Champagne Brut (coupe)',
        description: 'Fine bubbles with white peach, brioche and a crisp mineral finish.',
        descriptionFr: 'Bulles fines, pêche blanche, brioche et finale minérale.',
        price: 22,
        category: MenuCategory.beverages,
        imageUrl: uImg('1547595628-c61a29f496f0'),
        rating: 4.9,
        reviewCount: 95,
        isPopular: true,
        isVegan: true,
        isGlutenFree: true,
        ingredients: const ['Chardonnay', 'Pinot Noir', 'Meunier'],
        calories: 120,
      ),
      MenuItem(
        id: 'b3',
        name: 'Espresso Français',
        nameFr: 'Espresso Français',
        description: 'A rich, velvety single-origin espresso roasted in Paris.',
        descriptionFr: 'Espresso corsé et velouté, torréfié à Paris.',
        price: 5.5,
        category: MenuCategory.beverages,
        imageUrl: uImg('1510707577719-ae7c14805e3a'),
        rating: 4.6,
        reviewCount: 64,
        isVegan: true,
        isGlutenFree: true,
        ingredients: const ['Arabica coffee beans'],
        calories: 5,
      ),
      MenuItem(
        id: 'b4',
        name: 'Kir Royal',
        nameFr: 'Kir Royal',
        description: 'Crème de cassis topped with chilled champagne.',
        descriptionFr: 'Crème de cassis et champagne frappé.',
        price: 13,
        category: MenuCategory.beverages,
        imageUrl: uImg('1551024709-8f23befc6f87'),
        rating: 4.7,
        reviewCount: 77,
        isGlutenFree: true,
        ingredients: const ['Crème de cassis', 'Champagne'],
        calories: 160,
      ),
      MenuItem(
        id: 'b5',
        name: 'Citronnade Artisanale',
        nameFr: 'Citronnade Artisanale',
        description: 'House-pressed lemons, cane sugar and fresh mint over ice.',
        descriptionFr: 'Citrons pressés maison, sucre de canne et menthe fraîche glacée.',
        price: 6.5,
        category: MenuCategory.beverages,
        imageUrl: uImg('1513558161293-cdaf765ed2fd'),
        rating: 4.5,
        reviewCount: 52,
        isVegan: true,
        isGlutenFree: true,
        ingredients: const ['Lemons', 'Cane sugar', 'Fresh mint', 'Sparkling water'],
        calories: 90,
      ),

      // ---------------- CHEF'S SPECIALS ----------------
      MenuItem(
        id: 'c1',
        name: "Menu Dégustation du Chef (7 courses)",
        nameFr: 'Menu Dégustation du Chef (7 services)',
        description:
            'Our signature journey: amuse-bouche, tartare, lobster, beef Rossini, matured cheeses, pre-dessert and dessert of the day.',
        descriptionFr:
            'Le voyage signature : amuse-bouche, tartare, homard, bœuf Rossini, fromages affinés, pré-dessert et dessert du jour.',
        price: 125,
        category: MenuCategory.specials,
        imageUrl: uImg('1551218808-94e220e084d2'),
        rating: 5.0,
        reviewCount: 64,
        isPopular: true,
        isRecommended: true,
        isChefSpecial: true,
        ingredients: const ['Amuse-bouche', 'Tartare de saumon', 'Homard Thermidor', 'Filet de bœuf Rossini', 'Matured cheeses', 'Pre-dessert', 'Dessert du jour'],
        calories: 1350,
      ),
      MenuItem(
        id: 'c2',
        name: 'Homard Thermidor',
        nameFr: 'Homard Thermidor',
        description: 'Whole Breton lobster grilled with a classic cognac, mustard and Comté sauce.',
        descriptionFr: 'Homard breton entier gratiné, sauce classique au cognac, moutarde et Comté.',
        price: 56,
        category: MenuCategory.specials,
        imageUrl: uImg('1559737558-2f5a35f4523b'),
        rating: 4.9,
        reviewCount: 88,
        isPopular: true,
        isChefSpecial: true,
        isGlutenFree: true,
        ingredients: const ['Breton lobster', 'Cognac', 'Dijon mustard', 'Comté cheese', 'Cream', 'Tarragon'],
        calories: 620,
      ),
      MenuItem(
        id: 'c3',
        name: 'Pigeon Rôti aux Figues',
        nameFr: 'Pigeon Rôti aux Figues',
        description: 'Roasted Bresse pigeon with figs, pistachio and a spiced reduction.',
        descriptionFr: 'Pigeon de Bresse rôti, figues, pistaches et réduction épicée.',
        price: 42,
        category: MenuCategory.specials,
        imageUrl: uImg('1432139555190-58524dae6a55'),
        rating: 4.8,
        reviewCount: 73,
        isChefSpecial: true,
        isGlutenFree: true,
        ingredients: const ['Bresse pigeon', 'Fresh figs', 'Pistachio', 'Cinnamon', 'Pigeon jus'],
        calories: 550,
      ),
      MenuItem(
        id: 'c4',
        name: 'Volaille de Bresse aux Morilles',
        nameFr: 'Volaille de Bresse aux Morilles',
        description: 'Poached Bresse chicken with morel mushrooms, vin jaune and a vin jaune cream.',
        descriptionFr: 'Volaille de Bresse pochée, morilles, vin jaune et crème au vin jaune.',
        price: 38,
        category: MenuCategory.specials,
        imageUrl: uImg('1546833999-b9f581a1996d'),
        rating: 4.7,
        reviewCount: 59,
        isChefSpecial: true,
        ingredients: const ['Bresse chicken', 'Morel mushrooms', 'Vin jaune', 'Cream', 'Shallots'],
        calories: 580,
      ),
    ];
  }

  static const List<Coupon> coupons = [
    Coupon(code: 'GOUT10', type: 'percent', value: 10, minOrder: 0, description: '10% off your order'),
    Coupon(code: 'PARIS20', type: 'fixed', value: 20, minOrder: 80, description: '€20 off orders over €80'),
    Coupon(code: 'WELCOME15', type: 'percent', value: 15, minOrder: 40, description: '15% off orders over €40'),
  ];

  static List<Map<String, dynamic>> demoOrderJson() {
    final now = DateTime.now();
    final menu = {for (final m in menuItems()) m.id: m};
    CartLine line(String id, int qty) {
      final m = menu[id]!;
      return CartLine(itemId: m.id, name: m.name, nameFr: m.nameFr, price: m.price, imageUrl: m.imageUrl, quantity: qty);
    }

    final samples = <List<Object>>[
      [['m2', 1], ['s1', 2], ['d1', 2], ['b1', 1], 'completed', 0, 'delivery', 'Camille Laurent', 'camille@example.com'],
      [['c1', 1], ['b2', 2], 'completed', 1, 'delivery', 'Julien Martin', 'julien@example.com'],
      [['m1', 1], ['m7', 1], ['b5', 2], 'completed', 1, 'takeaway', 'Sofia Rossi', 'sofia@example.com'],
      [['s4', 1], ['m4', 1], ['d3', 1], 'completed', 2, 'delivery', 'Camille Laurent', 'camille@example.com'],
      [['m3', 2], ['s3', 2], ['b1', 2], 'completed', 3, 'delivery', 'Thomas Dubois', 'thomas@example.com'],
      [['c2', 1], ['s2', 1], ['d2', 1], ['b2', 1], 'completed', 4, 'delivery', 'Amélie Rousseau', 'amelie@example.com'],
      [['m7', 2], ['d1', 1], ['b3', 2], 'completed', 5, 'takeaway', 'Lucas Bernard', 'lucas@example.com'],
      [['m1', 1], ['d4', 1], ['b4', 1], 'completed', 6, 'delivery', 'Camille Laurent', 'camille@example.com'],
      [['c3', 1], ['s6', 1], ['d5', 1], 'preparing', 0, 'delivery', 'Julien Martin', 'julien@example.com'],
      [['m4', 1], ['b5', 1], 'confirmed', 0, 'takeaway', 'Sofia Rossi', 'sofia@example.com'],
    ];

    final orders = <Map<String, dynamic>>[];
    var seq = 1;
    for (final raw in samples) {
      // Each sample is a list: [maybe items..., status, daysAgo, fulfillment, name, email]
      // Samples with two item groups are wrapped in a single list; normalise below.
      final List<List<Object>> itemGroups = [];
      int idx = 0;
      while (idx < raw.length && raw[idx] is List) {
        itemGroups.add((raw[idx] as List).cast<Object>());
        idx++;
      }
      final status = raw[idx++] as String;
      final daysAgo = raw[idx++] as int;
      final fulfillment = raw[idx++] as String;
      final name = raw[idx++] as String;
      final email = raw[idx++] as String;
      final items = <CartLine>[];
      for (final g in itemGroups) {
        items.add(line(g[0] as String, g[1] as int));
      }
      final subtotal = items.fold<double>(0, (s, l) => s + l.lineTotal);
      final deliveryFee = fulfillment == 'delivery' && subtotal < 60 ? 4.9 : 0.0;
      final total = subtotal + deliveryFee;
      final created = now.subtract(Duration(days: daysAgo, hours: 2 + seq % 5));
      orders.add(Order(
        id: 'ord_seed_$seq',
        orderNumber: 'MDG-${_dateCode(created)}-${1000 + seq}',
        userId: null,
        customerName: name,
        email: email,
        phone: '+33 6 12 34 56 ${(10 + seq).toString().padLeft(2, '0')}',
        address: '12 Rue de Rivoli',
        city: 'Paris',
        postalCode: '75004',
        fulfillment: fulfillment,
        paymentMethod: seq.isEven ? 'card' : 'cash',
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        total: total,
        status: status,
        createdAt: created,
        updatedAt: created.add(const Duration(minutes: 45)),
      ).toJson());
      seq++;
    }
    return orders;
  }

  static String _dateCode(DateTime d) =>
      '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';

  static List<Map<String, dynamic>> demoReservationJson() {
    final now = DateTime.now();
    String d(int offset) {
      final x = now.add(Duration(days: offset));
      return '${x.year}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';
    }

    final list = [
      Reservation(id: 'res_seed_1', code: 'MDG-R-1042', name: 'Camille Laurent', email: 'camille@example.com', phone: '+33 6 12 34 56 78', date: d(1), time: '19:30', guests: 2, seating: 'indoor', notes: 'Anniversary dinner', status: 'confirmed', createdAt: now.subtract(const Duration(days: 2))),
      Reservation(id: 'res_seed_2', code: 'MDG-R-1043', name: 'Julien Martin', email: 'julien@example.com', phone: '+33 6 98 76 54 32', date: d(1), time: '20:00', guests: 4, seating: 'outdoor', notes: '', status: 'pending', createdAt: now.subtract(const Duration(hours: 5))),
      Reservation(id: 'res_seed_3', code: 'MDG-R-1044', name: 'Amélie Rousseau', email: 'amelie@example.com', phone: '+33 6 44 55 66 77', date: d(3), time: '20:30', guests: 6, seating: 'indoor', notes: 'Vegetarian menu for two guests', status: 'confirmed', createdAt: now.subtract(const Duration(days: 1))),
      Reservation(id: 'res_seed_4', code: 'MDG-R-1045', name: 'Thomas Dubois', email: 'thomas@example.com', phone: '+33 6 11 22 33 44', date: d(2), time: '12:30', guests: 2, seating: 'outdoor', notes: '', status: 'pending', createdAt: now.subtract(const Duration(hours: 2))),
    ];
    return list.map((e) => e.toJson()).toList();
  }

  static List<Map<String, dynamic>> demoReviewJson() {
    final now = DateTime.now();
    final list = [
      Review(id: 'rev_1', itemId: 'm2', userId: 'seed', userName: 'Camille L.', rating: 5, comment: 'The Rossini is simply unforgettable. Perfectly cooked and beautifully presented.', createdAt: now.subtract(const Duration(days: 3))),
      Review(id: 'rev_2', itemId: 'd1', userId: 'seed', userName: 'Julien M.', rating: 5, comment: 'Best crème brûlée in Paris. The caramel crunch is perfect.', createdAt: now.subtract(const Duration(days: 5))),
      Review(id: 'rev_3', itemId: 'c1', userId: 'seed', userName: 'Amélie R.', rating: 5, comment: 'Seven courses of pure magic. The sommelier pairing was outstanding.', createdAt: now.subtract(const Duration(days: 1))),
      Review(id: 'rev_4', itemId: 'm7', userId: 'seed', userName: 'Sofia R.', rating: 4, comment: 'Rich truffle flavour and silky pasta. Portion could be a little larger.', createdAt: now.subtract(const Duration(days: 2))),
    ];
    return list.map((e) => e.toJson()).toList();
  }
}

/// Static gallery of atmosphere and food photography.
class GalleryItem {
  final String url;
  final String caption;
  final String captionFr;
  final String category;
  const GalleryItem(this.url, this.caption, this.captionFr, this.category);
}

class SiteContent {
  SiteContent._();

  static final List<GalleryItem> gallery = [
    GalleryItem('https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=1200&q=80', 'The main dining room', 'La salle principale', 'Interior'),
    GalleryItem('https://images.unsplash.com/photo-1552566626-52f8b828add9?auto=format&fit=crop&w=1200&q=80', 'Warm evening light', 'Lumière chaude du soir', 'Interior'),
    GalleryItem(uImg('1559339352-11d035aa65de', w: 1200), 'Private salon', 'Le salon privé', 'Interior'),
    GalleryItem(uImg('1559329007-40df8a9345d8', w: 1200), 'Terrace at golden hour', 'La terrasse à l\'heure dorée', 'Terrace'),
    GalleryItem(uImg('1466978913421-dad2ebd01d17', w: 1200), 'Table set for two', 'Table dressée pour deux', 'Interior'),
    GalleryItem(uImg('1550966871-3ed3cdb5ed0c', w: 1200), 'Chef at work', 'Le chef à l\'œuvre', 'Kitchen'),
    GalleryItem(uImg('1555396273-367ea4eb4db5', w: 1200), 'Bar & champagne', 'Bar & champagne', 'Interior'),
    GalleryItem(uImg('1424847651672-bf20a4b0982b', w: 1200), 'The garden room', 'La véranda', 'Interior'),
    GalleryItem(uImg('1514933651103-005eec06c04b', w: 1200), 'After-dark ambience', 'Ambiance nocturne', 'Interior'),
    GalleryItem(uImg('1521017432531-fbd92d768814', w: 1200), 'Morning coffee', 'Le café du matin', 'Lifestyle'),
    GalleryItem(uImg('1551218808-94e220e084d2', w: 1200), 'Signature plating', 'Dressage signature', 'Dishes'),
    GalleryItem(uImg('1600891964092-4316c288032e', w: 1200), 'Filet de Bœuf Rossini', 'Filet de Bœuf Rossini', 'Dishes'),
  ];

  static const List<Map<String, String>> chefs = [
    {
      'name': 'Laurent Moreau',
      'role': 'Executive Chef',
      'roleFr': 'Chef exécutif',
      'bio': 'Trained under three-star masters in Lyon and Paris, Laurent builds menus around the rhythm of the seasons and the finest French producers.',
      'bioFr': 'Formé auprès de maîtres étoilés à Lyon et Paris, Laurent compose ses menus au rythme des saisons et des meilleurs producteurs français.',
      'image': 'https://images.unsplash.com/photo-1577219491135-ce391730fb2c?auto=format&fit=crop&w=900&q=80',
      'specialty': 'Filet de Bœuf Rossini',
    },
    {
      'name': 'Élodie Marchand',
      'role': 'Head Pastry Chef',
      'roleFr': 'Chef pâtissière',
      'bio': 'Élodie turns classic French patisserie into delicate, modern plated desserts with a rare sense of balance.',
      'bioFr': 'Élodie transforme la pâtisserie française classique en desserts modernes et délicats, d\'un équilibre rare.',
      'image': 'https://images.unsplash.com/photo-1583394293214-28ded15ee548?auto=format&fit=crop&w=900&q=80',
      'specialty': 'Crème Brûlée à la Vanille',
    },
    {
      'name': 'Antoine Lefèvre',
      'role': 'Head Sommelier',
      'roleFr': 'Chef sommelier',
      'bio': 'With 600 labels in the cellar, Antoine guides guests through Burgundy, Bordeaux and small biodynamic growers.',
      'bioFr': 'Avec 600 références en cave, Antoine guide les convives entre Bourgogne, Bordeaux et petits vignerons biodynamiques.',
      'image': 'https://images.unsplash.com/photo-1581299894007-aaa50297cf16?auto=format&fit=crop&w=900&q=80',
      'specialty': 'Champagne Brut',
    },
    {
      'name': 'Marion Petit',
      'role': 'Sous Chef',
      'roleFr': 'Sous-chef',
      'bio': 'Marion leads the hot kitchen with precision and calm, perfecting sauces and seasonal vegetable dishes.',
      'bioFr': 'Marion dirige la cuisine chaude avec précision et sérénité, perfectionnant sauces et légumes de saison.',
      'image': 'https://images.unsplash.com/photo-1607631568010-a87245c0daf8?auto=format&fit=crop&w=900&q=80',
      'specialty': 'Risotto aux Champignons',
    },
  ];

  static const List<Map<String, dynamic>> testimonials = [
    {
      'name': 'Camille Laurent',
      'role': 'Food critic, Le Gourmet',
      'quote': 'An evening at Maison du Goût feels like a love letter to French cooking. Every plate has a story.',
      'quoteFr': 'Une soirée à la Maison du Goût est une lettre d\'amour à la cuisine française. Chaque assiette raconte une histoire.',
      'rating': 5,
    },
    {
      'name': 'Julien Martin',
      'role': 'Regular guest',
      'quote': 'The tasting menu is theatre. The service is warm, precise and never rushed. My favourite table in Paris.',
      'quoteFr': 'Le menu dégustation est un spectacle. Le service est chaleureux, précis et jamais pressé. Ma table préférée à Paris.',
      'rating': 5,
    },
    {
      'name': 'Sofia Rossi',
      'role': 'Travel writer',
      'quote': 'From the first champagne pour to the last bite of crème brûlée, everything is effortless luxury.',
      'quoteFr': 'De la première coupe de champagne à la dernière bouchée de crème brûlée, tout est d\'un luxe naturel.',
      'rating': 5,
    },
    {
      'name': 'Amélie Rousseau',
      'role': 'Local guide',
      'quote': 'The terrace on a summer evening, with the tasting menu and wine pairing, is pure Parisian magic.',
      'quoteFr': 'La terrasse un soir d\'été, avec le menu dégustation et l\'accord mets-vins, c\'est la magie parisienne.',
      'rating': 5,
    },
  ];

  static const List<Map<String, String>> faqs = [
    {
      'q': 'Do I need a reservation?',
      'a': 'We recommend booking a table in advance, especially for dinner and weekends. You can reserve online in under a minute through our Reservations page.',
      'qFr': 'Faut-il réserver ?',
      'aFr': 'Nous recommandons de réserver à l\'avance, surtout pour le dîner et les week-ends. Vous pouvez réserver en ligne en moins d\'une minute depuis notre page Réservations.',
    },
    {
      'q': 'What are your opening hours?',
      'a': 'We are open every day. Lunch is served from 12:00 to 14:30 and dinner from 19:00 to 22:30.',
      'qFr': 'Quels sont vos horaires d\'ouverture ?',
      'aFr': 'Nous sommes ouverts tous les jours. Le déjeuner est servi de 12h00 à 14h30 et le dîner de 19h00 à 22h30.',
    },
    {
      'q': 'Do you offer vegetarian and vegan options?',
      'a': 'Yes. Our menu marks vegetarian, vegan and gluten-free dishes clearly. Just filter the menu by dietary preference or tell us when you book.',
      'qFr': 'Proposez-vous des options végétariennes et véganes ?',
      'aFr': 'Oui. Notre carte indique clairement les plats végétariens, véganes et sans gluten. Filtrez la carte ou prévenez-nous lors de votre réservation.',
    },
    {
      'q': 'Can I order for delivery or takeaway?',
      'a': 'Yes. Order online for delivery in central Paris or takeaway from the restaurant. Delivery is free on orders over €60.',
      'qFr': 'Puis-je commander en livraison ou à emporter ?',
      'aFr': 'Oui. Commandez en ligne pour une livraison dans le centre de Paris ou à emporter au restaurant. La livraison est offerte dès 60 €.',
    },
    {
      'q': 'Do you host private events?',
      'a': 'Our private salon seats up to 24 guests. Contact us and our events team will tailor a menu and wine pairing for your occasion.',
      'qFr': 'Organisez-vous des événements privés ?',
      'aFr': 'Notre salon privé accueille jusqu\'à 24 convives. Contactez-nous et notre équipe concevra un menu et un accord mets-vins sur mesure.',
    },
    {
      'q': 'Can you accommodate allergies and dietary needs?',
      'a': 'Absolutely. Please add your requirements to the special requests field when you book, and our kitchen will adapt your dishes.',
      'qFr': 'Pouvez-vous tenir compte des allergies et régimes particuliers ?',
      'aFr': 'Bien sûr. Indiquez vos besoins dans le champ demandes spéciales lors de la réservation et notre cuisine adaptera vos plats.',
    },
  ];

  static const List<String> reservationSlots = [
    '12:00', '12:30', '13:00', '13:30',
    '19:00', '19:30', '20:00', '20:30', '21:00', '21:30',
  ];
}
