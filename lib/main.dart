import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final state = KitchenPalAppState(store: SharedPreferencesStore(prefs));
  await state.load();
  runApp(KitchenPalApp(state: state));
}

class KitchenPalApp extends StatelessWidget {
  const KitchenPalApp({super.key, required this.state});

  final KitchenPalAppState state;

  @override
  Widget build(BuildContext context) {
    GoogleFonts.config.allowRuntimeFetching = false;
    return KitchenPalScope(
      state: state,
      child: MaterialApp(
        title: 'KitchenPal',
        theme: KitchenPalTheme.light(),
        home: const KitchenPalRoot(),
      ),
    );
  }
}

class KitchenPalTheme {
  static ThemeData light() {
    final colorScheme = const ColorScheme.light(
      primary: KitchenPalColors.sageDark,
      onPrimary: Colors.white,
      secondary: KitchenPalColors.lavenderDark,
      onSecondary: Colors.white,
      surface: KitchenPalColors.surface,
      onSurface: KitchenPalColors.ink,
      error: KitchenPalColors.roseDark,
      onError: Colors.white,
    );

    final baseTextTheme =
        GoogleFonts.dmSansTextTheme(
          Typography.material2021().englishLike,
        ).apply(
          bodyColor: KitchenPalColors.ink,
          displayColor: KitchenPalColors.ink,
        );

    final textTheme = baseTextTheme.copyWith(
      headlineLarge: GoogleFonts.playfairDisplay(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.15,
      ),
      headlineMedium: GoogleFonts.playfairDisplay(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      titleLarge: GoogleFonts.playfairDisplay(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: KitchenPalColors.cream,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: KitchenPalColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KitchenPalColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: KitchenPalColors.border,
        thickness: 1,
        space: 1,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: KitchenPalColors.surface,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: KitchenPalColors.sageDark,
        unselectedItemColor: KitchenPalColors.mutedInk,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KitchenPalColors.sageDark,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          minimumSize: const Size.fromHeight(48),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          minimumSize: const Size.fromHeight(48),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: KitchenPalColors.mutedInk,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class KitchenPalColors {
  static const sage = Color(0xFFB5C9B7);
  static const sageLight = Color(0xFFE8F0E9);
  static const sageDark = Color(0xFF6B8F6E);

  static const peach = Color(0xFFF2C9B0);
  static const peachLight = Color(0xFFFDF0E8);
  static const peachDark = Color(0xFFC4845A);

  static const lavender = Color(0xFFC5B8DC);
  static const lavenderLight = Color(0xFFEDE8F7);
  static const lavenderDark = Color(0xFF7A6BA0);

  static const butter = Color(0xFFF5E6A3);
  static const butterLight = Color(0xFFFDFAEC);
  static const butterDark = Color(0xFFA08C30);

  static const rose = Color(0xFFF0C4C4);
  static const roseLight = Color(0xFFFDF0F0);
  static const roseDark = Color(0xFFA85A5A);

  static const sky = Color(0xFFB8D8E8);
  static const skyLight = Color(0xFFEBF5FA);
  static const skyDark = Color(0xFF4A7F9E);

  static const mint = Color(0xFFA8D5C2);
  static const mintLight = Color(0xFFE6F5EF);
  static const mintDark = Color(0xFF3D8A6B);

  static const cream = Color(0xFFFAF7F2);
  static const border = Color(0xFFE5E0D8);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF2D2A26);
  static const mutedInk = Color(0xFF7A756E);
}

class KitchenPalScope extends InheritedNotifier<KitchenPalAppState> {
  const KitchenPalScope({
    super.key,
    required KitchenPalAppState state,
    required super.child,
  }) : super(notifier: state);

  static KitchenPalAppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<KitchenPalScope>();
    final state = scope?.notifier;
    assert(state != null, 'KitchenPalScope not found in widget tree.');
    return state!;
  }
}

abstract interface class KitchenPalKeyValueStore {
  String? getString(String key);
  bool? getBool(String key);
  Future<void> setString(String key, String value);
  Future<void> setBool(String key, bool value);
}

class SharedPreferencesStore implements KitchenPalKeyValueStore {
  SharedPreferencesStore(this._prefs);
  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
}

class MemoryStore implements KitchenPalKeyValueStore {
  final Map<String, Object?> _values = {};

  @override
  String? getString(String key) => _values[key] as String?;

  @override
  bool? getBool(String key) => _values[key] as bool?;

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    _values[key] = value;
  }
}

enum KitchenPalRole { user, assistant }

class KitchenPalMessage {
  const KitchenPalMessage({
    required this.role,
    required this.text,
    required this.createdAt,
  });

  final KitchenPalRole role;
  final String text;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'role': role.name,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
  };

  factory KitchenPalMessage.fromJson(Map<String, Object?> json) =>
      KitchenPalMessage(
        role: KitchenPalRole.values.byName(json['role'] as String),
        text: json['text'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class PantryStockItem {
  PantryStockItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.dateAdded,
    this.expiryDate,
    this.estimatedExpiryDate,
  });

  final String id;
  final String name;
  final String quantity;
  final DateTime dateAdded;
  final DateTime? expiryDate;
  final DateTime? estimatedExpiryDate;

  DateTime? get bestExpiry => expiryDate ?? estimatedExpiryDate;

  int? daysLeft({DateTime? now}) {
    final expiry = bestExpiry;
    if (expiry == null) return null;
    final today = (now ?? DateTime.now());
    final end = DateTime(expiry.year, expiry.month, expiry.day);
    final start = DateTime(today.year, today.month, today.day);
    return end.difference(start).inDays;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'dateAdded': dateAdded.toIso8601String(),
    'expiryDate': expiryDate?.toIso8601String(),
    'estimatedExpiryDate': estimatedExpiryDate?.toIso8601String(),
  };

  factory PantryStockItem.fromJson(Map<String, Object?> json) =>
      PantryStockItem(
        id: json['id'] as String,
        name: json['name'] as String,
        quantity: json['quantity'] as String,
        dateAdded: DateTime.parse(json['dateAdded'] as String),
        expiryDate: json['expiryDate'] == null
            ? null
            : DateTime.parse(json['expiryDate'] as String),
        estimatedExpiryDate: json['estimatedExpiryDate'] == null
            ? null
            : DateTime.parse(json['estimatedExpiryDate'] as String),
      );
}

enum GroceryCategory {
  produce,
  dairy,
  proteins,
  grains,
  pantry,
  frozen,
  beverages,
  other,
}

class GroceryItem {
  const GroceryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.priority,
    this.done = false,
  });

  final String id;
  final String name;
  final GroceryCategory category;
  final int priority;
  final bool done;

  GroceryItem copyWith({bool? done}) => GroceryItem(
    id: id,
    name: name,
    category: category,
    priority: priority,
    done: done ?? this.done,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'category': category.name,
    'priority': priority,
    'done': done,
  };

  factory GroceryItem.fromJson(Map<String, Object?> json) => GroceryItem(
    id: json['id'] as String,
    name: json['name'] as String,
    category: GroceryCategory.values.byName(json['category'] as String),
    priority: (json['priority'] as num).toInt(),
    done: json['done'] as bool? ?? false,
  );
}

class KitchenPalAppState extends ChangeNotifier {
  KitchenPalAppState({required this.store});

  final KitchenPalKeyValueStore store;

  static const _pantryKey = 'kitchenpal.pantry.v1';
  static const _groceryKey = 'kitchenpal.grocery.v1';
  static const _messagesKey = 'kitchenpal.chat.v1';
  static const _onboardingKey = 'kitchenpal.onboardingDone.v1';

  bool _onboardingDone = false;
  List<PantryStockItem> _pantry = [];
  List<GroceryItem> _grocery = [];
  List<KitchenPalMessage> _messages = [];

  bool get onboardingDone => _onboardingDone;
  List<PantryStockItem> get pantry => List.unmodifiable(_pantry);
  List<GroceryItem> get grocery => List.unmodifiable(_grocery);
  List<KitchenPalMessage> get messages => List.unmodifiable(_messages);

  Future<void> load() async {
    _onboardingDone = store.getBool(_onboardingKey) ?? false;

    final pantryRaw = store.getString(_pantryKey);
    if (pantryRaw != null && pantryRaw.isNotEmpty) {
      final decoded = jsonDecode(pantryRaw) as List<dynamic>;
      _pantry = decoded
          .map(
            (e) => PantryStockItem.fromJson((e as Map).cast<String, Object?>()),
          )
          .toList(growable: false);
    }

    final groceryRaw = store.getString(_groceryKey);
    if (groceryRaw != null && groceryRaw.isNotEmpty) {
      final decoded = jsonDecode(groceryRaw) as List<dynamic>;
      _grocery = decoded
          .map((e) => GroceryItem.fromJson((e as Map).cast<String, Object?>()))
          .toList(growable: false);
    }

    final messagesRaw = store.getString(_messagesKey);
    if (messagesRaw != null && messagesRaw.isNotEmpty) {
      final decoded = jsonDecode(messagesRaw) as List<dynamic>;
      _messages = decoded
          .map(
            (e) =>
                KitchenPalMessage.fromJson((e as Map).cast<String, Object?>()),
          )
          .toList(growable: false);
    }

    if (_grocery.isEmpty) {
      _grocery = KitchenPalAssistantEngine.buildGroceryList(pantry: _pantry);
      await _persistGrocery();
    }

    if (_messages.isEmpty) {
      final now = DateTime.now();
      final expiringSoon =
          _pantry
              .where(
                (e) =>
                    (e.daysLeft(now: now) ?? 999) >= 0 &&
                    (e.daysLeft(now: now) ?? 999) <= 3,
              )
              .toList(growable: false)
            ..sort(
              (a, b) => (a.daysLeft(now: now) ?? 999).compareTo(
                b.daysLeft(now: now) ?? 999,
              ),
            );

      _messages = [
        KitchenPalMessage(
          role: KitchenPalRole.assistant,
          text: _pantry.isEmpty
              ? "Hey! I'm KitchenPal 👋 Tell me what you've got at home and I'll help you keep track, plan meals, and never run out of the essentials. You can start by listing a few things in your fridge or pantry!"
              : "Welcome back! Here's a quick snapshot of your pantry: ${_pantry.length} items. ${expiringSoon.isEmpty ? 'Nothing urgent right now.' : 'Expiring soon: ${expiringSoon.take(3).map((e) => e.name).join(', ')}.'} Want to update anything or see what you can cook today?",
          createdAt: DateTime.now(),
        ),
      ];
    }

    notifyListeners();
  }

  Future<void> setOnboardingDone(bool value) async {
    _onboardingDone = value;
    await store.setBool(_onboardingKey, value);
    notifyListeners();
  }

  Future<void> addPantryItem({
    required String name,
    required String quantity,
    DateTime? expiryDate,
  }) async {
    final now = DateTime.now();
    final estimated = expiryDate == null
        ? KitchenPalAssistantEngine.estimateExpiry(
            name: name,
            dateAdded: now,
            quantity: quantity,
          )
        : null;
    final item = PantryStockItem(
      id: now.microsecondsSinceEpoch.toString(),
      name: name.trim(),
      quantity: quantity.trim().isEmpty ? '1' : quantity.trim(),
      dateAdded: now,
      expiryDate: expiryDate,
      estimatedExpiryDate: estimated,
    );
    _pantry = [..._pantry, item];
    await _persistPantry();
    await recomputeGrocery();
    notifyListeners();
  }

  Future<void> removePantryItem(String id) async {
    _pantry = _pantry.where((e) => e.id != id).toList(growable: false);
    await _persistPantry();
    await recomputeGrocery();
    notifyListeners();
  }

  Future<void> toggleGroceryDone(String id) async {
    _grocery = _grocery
        .map((e) => e.id == id ? e.copyWith(done: !e.done) : e)
        .toList(growable: false);
    await _persistGrocery();
    notifyListeners();
  }

  Future<void> addUserMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _messages = [
      ..._messages,
      KitchenPalMessage(
        role: KitchenPalRole.user,
        text: trimmed,
        createdAt: DateTime.now(),
      ),
    ];
    await _persistMessages();
    notifyListeners();
  }

  Future<void> addAssistantMessage(String text) async {
    _messages = [
      ..._messages,
      KitchenPalMessage(
        role: KitchenPalRole.assistant,
        text: text.trim(),
        createdAt: DateTime.now(),
      ),
    ];
    await _persistMessages();
    notifyListeners();
  }

  Future<void> handleUserChat(String text) async {
    await addUserMessage(text);
    final result = KitchenPalAssistantEngine.reply(
      input: text,
      pantry: _pantry,
    );
    if (result.upserts.isNotEmpty) {
      var pantry = [..._pantry];
      for (final u in result.upserts) {
        pantry.add(
          PantryStockItem(
            id: u.id,
            name: u.name,
            quantity: u.quantity,
            dateAdded: u.dateAdded,
            expiryDate: u.expiryDate,
            estimatedExpiryDate: u.estimatedExpiryDate,
          ),
        );
      }
      _pantry = pantry;
      await _persistPantry();
      await recomputeGrocery();
    }
    if (result.groceryReplace != null) {
      _grocery = result.groceryReplace!;
      await _persistGrocery();
    }
    await addAssistantMessage(result.text);
  }

  Future<void> recomputeGrocery() async {
    _grocery = KitchenPalAssistantEngine.buildGroceryList(
      pantry: _pantry,
      existing: _grocery,
    );
    await _persistGrocery();
  }

  Future<void> _persistPantry() => store.setString(
    _pantryKey,
    jsonEncode(_pantry.map((e) => e.toJson()).toList()),
  );
  Future<void> _persistGrocery() => store.setString(
    _groceryKey,
    jsonEncode(_grocery.map((e) => e.toJson()).toList()),
  );
  Future<void> _persistMessages() => store.setString(
    _messagesKey,
    jsonEncode(_messages.map((e) => e.toJson()).toList()),
  );
}

class AssistantReply {
  const AssistantReply({
    required this.text,
    this.upserts = const [],
    this.groceryReplace,
  });

  final String text;
  final List<PantryStockItem> upserts;
  final List<GroceryItem>? groceryReplace;
}

class KitchenPalAssistantEngine {
  static AssistantReply reply({
    required String input,
    required List<PantryStockItem> pantry,
  }) {
    final lower = input.toLowerCase();
    if (_looksLikeGroceryQuestion(lower)) {
      final list = buildGroceryList(pantry: pantry);
      return AssistantReply(text: _formatGroceryList(list));
    }
    if (_looksLikeRecipeQuestion(lower)) {
      final recipes = _suggestRecipes(pantry: pantry);
      return AssistantReply(text: _formatRecipes(recipes, pantry: pantry));
    }

    final parsed = _parsePantryUpdate(input);
    if (parsed.items.isNotEmpty) {
      final now = DateTime.now();
      final upserts = parsed.items
          .map((e) {
            final expiry = e.expiryDate;
            return PantryStockItem(
              id: '${now.microsecondsSinceEpoch}-${e.name.hashCode}',
              name: e.name,
              quantity: e.quantity,
              dateAdded: now,
              expiryDate: expiry,
              estimatedExpiryDate: expiry == null
                  ? estimateExpiry(
                      name: e.name,
                      dateAdded: now,
                      quantity: e.quantity,
                    )
                  : null,
            );
          })
          .toList(growable: false);

      final summary = StringBuffer()
        ..writeln("Got it — I added these to your pantry:")
        ..writeln();

      for (final item in upserts) {
        final days = item.daysLeft(now: now);
        final freshness = days == null
            ? 'freshness unknown'
            : (days < 0)
            ? 'likely past its best date'
            : (days == 0)
            ? 'best used today'
            : (days == 1)
            ? 'good for about 1 more day'
            : 'good for about $days more days';
        final note = item.expiryDate == null ? " (estimated)" : '';
        summary.writeln("- ${item.name} — ${item.quantity} — $freshness$note");
      }

      final expiringSoon = upserts
          .where(
            (e) =>
                (e.daysLeft(now: now) ?? 99) <= 3 &&
                (e.daysLeft(now: now) ?? 99) >= 0,
          )
          .toList(growable: false);
      if (expiringSoon.isNotEmpty) {
        summary
          ..writeln()
          ..writeln(
            "Friendly heads-up: a couple items may be expiring soon (≤ 3 days). Want me to suggest 2–3 meals to use them up?",
          );
      } else {
        summary
          ..writeln()
          ..writeln(
            "Want recipe ideas with what you have, or a grocery list to round things out?",
          );
      }

      return AssistantReply(
        text: summary.toString().trimRight(),
        upserts: upserts,
      );
    }

    return const AssistantReply(
      text:
          "I can help with pantry tracking, grocery lists, expiry estimates, or quick recipe ideas. Tell me what you’ve got at home (even a short list), or ask “what can I cook?”",
    );
  }

  static bool _looksLikeGroceryQuestion(String lower) =>
      lower.contains('what should i buy') ||
      lower.contains('grocery') ||
      lower.contains('shopping list') ||
      lower.contains('what do i need');

  static bool _looksLikeRecipeQuestion(String lower) =>
      lower.contains('what can i cook') ||
      lower.contains('recipe') ||
      lower.contains('what should i make') ||
      lower.contains('meal idea');

  static DateTime? estimateExpiry({
    required String name,
    required DateTime dateAdded,
    required String quantity,
  }) {
    final n = name.toLowerCase();
    final days = switch (n) {
      _ when n.contains('chicken') => 2,
      _ when n.contains('fish') => 2,
      _ when n.contains('ground beef') => 2,
      _ when n.contains('beef') => 4,
      _ when n.contains('milk') => 7,
      _ when n.contains('yogurt') => 10,
      _ when n.contains('egg') => 28,
      _ when n.contains('bread') => 5,
      _ when n.contains('spinach') => 3,
      _ when n.contains('lettuce') => 5,
      _ when n.contains('broccoli') => 5,
      _ when n.contains('berries') => 3,
      _ when n.contains('banana') => 5,
      _ when n.contains('apple') => 21,
      _ when n.contains('cheese') => 21,
      _
          when n.contains('pasta') &&
              (n.contains('dry') || n.contains('dried')) =>
        730,
      _ when n.contains('rice') => 730,
      _ when n.contains('flour') => 365,
      _ when n.contains('olive oil') => 365,
      _ => null,
    };
    if (days == null) return null;

    final q = quantity.toLowerCase();
    final factor = (q.contains('half') || q.contains('1/2')) ? 0.7 : 1.0;
    return dateAdded.add(Duration(days: (days * factor).round()));
  }

  static GroceryCategory categorizeGrocery(String name) {
    final n = name.toLowerCase();
    if (_any(n, ['milk', 'cheese', 'yogurt', 'butter', 'egg'])) {
      return GroceryCategory.dairy;
    }
    if (_any(n, ['chicken', 'beef', 'fish', 'tofu', 'beans'])) {
      return GroceryCategory.proteins;
    }
    if (_any(n, [
      'apple',
      'banana',
      'spinach',
      'lettuce',
      'broccoli',
      'onion',
      'garlic',
      'tomato',
      'lemon',
      'lime',
    ])) {
      return GroceryCategory.produce;
    }
    if (_any(n, ['bread', 'pasta', 'rice', 'oats', 'tortilla'])) {
      return GroceryCategory.grains;
    }
    if (_any(n, ['frozen'])) return GroceryCategory.frozen;
    if (_any(n, ['juice', 'coffee', 'tea'])) return GroceryCategory.beverages;
    if (_any(n, [
      'salt',
      'pepper',
      'oil',
      'flour',
      'sugar',
      'spice',
      'sauce',
    ])) {
      return GroceryCategory.pantry;
    }
    return GroceryCategory.other;
  }

  static bool _any(String text, List<String> parts) => parts.any(text.contains);

  static List<GroceryItem> buildGroceryList({
    required List<PantryStockItem> pantry,
    List<GroceryItem> existing = const [],
  }) {
    final now = DateTime.now();
    final urgent = <String>{};

    for (final item in pantry) {
      final days = item.daysLeft(now: now);
      if (days != null && days >= 0 && days <= 3) {
        urgent.add(item.name.toLowerCase());
      }
      final q = item.quantity.toLowerCase();
      if (_any(q, [
        'nearly out',
        'almost out',
        'running low',
        'low',
        'last',
        'few',
      ])) {
        urgent.add(item.name.toLowerCase());
      }
    }

    final baseline = <String>[
      'Fresh fruit',
      'Leafy greens',
      'Milk or yogurt',
      'Eggs',
      'A protein (chicken/tofu/beans)',
      'Whole grains (rice/oats/bread)',
    ];

    final items = <GroceryItem>[];
    for (var i = 0; i < baseline.length; i++) {
      final name = baseline[i];
      items.add(
        GroceryItem(
          id: 'base-$i',
          name: name,
          category: categorizeGrocery(name),
          priority: i + 10,
          done: false,
        ),
      );
    }

    final urgentItems = urgent.take(6).toList(growable: false);
    for (var i = 0; i < urgentItems.length; i++) {
      final name = urgentItems[i];
      items.insert(
        0,
        GroceryItem(
          id: 'urgent-$i',
          name: 'Restock ${_titleCase(name)}',
          category: categorizeGrocery(name),
          priority: i,
          done: false,
        ),
      );
    }

    final existingDone = <String, bool>{
      for (final e in existing) e.name: e.done,
    };
    return items
        .map(
          (e) => existingDone.containsKey(e.name)
              ? e.copyWith(done: existingDone[e.name])
              : e,
        )
        .toList(growable: false)
      ..sort((a, b) => a.priority.compareTo(b.priority));
  }

  static String _formatGroceryList(List<GroceryItem> list) {
    final by = <GroceryCategory, List<GroceryItem>>{};
    for (final item in list) {
      by.putIfAbsent(item.category, () => []).add(item);
    }

    String labelFor(GroceryCategory c) => switch (c) {
      GroceryCategory.produce => 'Produce',
      GroceryCategory.dairy => 'Dairy',
      GroceryCategory.proteins => 'Proteins',
      GroceryCategory.grains => 'Grains',
      GroceryCategory.pantry => 'Pantry',
      GroceryCategory.frozen => 'Frozen',
      GroceryCategory.beverages => 'Beverages',
      GroceryCategory.other => 'Other',
    };

    final buffer = StringBuffer()
      ..writeln(
        "Here’s a practical grocery list based on what you’ve told me so far:",
      )
      ..writeln();

    for (final entry in by.entries) {
      buffer.writeln('${labelFor(entry.key)}:');
      for (final item in entry.value) {
        buffer.writeln('- ${item.name}');
      }
      buffer.writeln();
    }
    buffer.writeln(
      'Want it prioritized for a specific goal (quick dinners, budget, high-protein, etc.)?',
    );
    return buffer.toString().trimRight();
  }

  static List<_RecipeTemplate> _suggestRecipes({
    required List<PantryStockItem> pantry,
  }) {
    final names = pantry
        .map((e) => e.name.toLowerCase())
        .toList(growable: false);
    final expiring = pantry
        .where((e) => (e.daysLeft() ?? 999) <= 3 && (e.daysLeft() ?? 999) >= 0)
        .map((e) => e.name.toLowerCase())
        .toSet();

    final templates = <_RecipeTemplate>[
      const _RecipeTemplate(
        name: 'Lemon Pasta → bright + fast',
        needs: ['pasta', 'lemon', 'cheese', 'butter', 'olive oil'],
        steps:
            'Boil pasta. Toss with butter/olive oil, lemon zest + juice, and grated cheese. Season and serve.',
      ),
      const _RecipeTemplate(
        name: 'Pantry Omelet → use what’s close to expiring',
        needs: ['eggs', 'cheese', 'spinach', 'onion'],
        steps:
            'Sauté onion, add greens, pour whisked eggs, fold in cheese. Cook until set.',
      ),
      const _RecipeTemplate(
        name: 'Sheet-Pan Protein + Veg',
        needs: ['chicken', 'broccoli', 'olive oil', 'salt', 'pepper'],
        steps:
            'Toss protein + veg with oil and seasoning. Roast until cooked through. Serve with rice/bread if you have it.',
      ),
    ];

    templates.sort((a, b) {
      final aScore = a.needs.where(expiring.contains).length;
      final bScore = b.needs.where(expiring.contains).length;
      return bScore.compareTo(aScore);
    });

    if (names.isEmpty) return templates.take(2).toList(growable: false);
    return templates.take(3).toList(growable: false);
  }

  static String _formatRecipes(
    List<_RecipeTemplate> recipes, {
    required List<PantryStockItem> pantry,
  }) {
    final names = pantry
        .map((e) => e.name.toLowerCase())
        .toList(growable: false);
    final buffer = StringBuffer()
      ..writeln('Here are a few everyday ideas using what you’ve got:')
      ..writeln();

    for (final r in recipes) {
      final used = r.needs
          .where((n) => names.any((x) => x.contains(n)))
          .toList(growable: false);
      final missing = r.needs
          .where((n) => !names.any((x) => x.contains(n)))
          .toList(growable: false);
      buffer
        ..writeln(r.name)
        ..writeln(
          '- Key ingredients used: ${used.isEmpty ? '—' : used.map(_titleCase).join(', ')}',
        )
        ..writeln(
          '- Missing: ${missing.isEmpty ? 'None' : missing.map(_titleCase).join(', ')}',
        )
        ..writeln('- Steps: ${r.steps}')
        ..writeln();
    }

    buffer.writeln(
      'Want me to tailor these for a time limit or dietary preference (e.g., vegetarian, high-protein)?',
    );
    return buffer.toString().trimRight();
  }

  static _ParsedPantryUpdate _parsePantryUpdate(String input) {
    final text = input.trim();
    final lower = text.toLowerCase();
    final leadIn = [
      'i have ',
      "i've got ",
      'we have ',
      'in my fridge ',
      'in my pantry ',
      'at home ',
      'got ',
    ].firstWhere((p) => lower.startsWith(p), orElse: () => '');
    final raw = leadIn.isEmpty ? text : text.substring(leadIn.length);
    final parts = raw
        .split(RegExp(r'[,\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);

    final items = <_ParsedItem>[];
    for (final p in parts) {
      final m = RegExp(
        r'^(?<qty>\d+(\.\d+)?|\bhalf\b|\bquarter\b|\b1/2\b|\b1/4\b)?\s*(?<name>[a-zA-Z][^()]*?)(\s*\((?<meta>[^)]*)\))?$',
      ).firstMatch(p);
      if (m == null) continue;
      final name = (m.namedGroup('name') ?? '').trim();
      if (name.isEmpty) continue;
      final qty = (m.namedGroup('qty') ?? '').trim();
      final meta = (m.namedGroup('meta') ?? '').trim();
      final expiry = _parseExpiryMeta(meta);
      items.add(
        _ParsedItem(
          name: _titleCase(name),
          quantity: qty.isEmpty ? '1' : qty,
          expiryDate: expiry,
        ),
      );
    }

    return _ParsedPantryUpdate(items: items);
  }

  static DateTime? _parseExpiryMeta(String meta) {
    if (meta.isEmpty) return null;
    final lower = meta.toLowerCase();
    final inDays = RegExp(r'in\s+(?<n>\d+)\s+day').firstMatch(lower);
    if (inDays != null) {
      final n = int.parse(inDays.namedGroup('n')!);
      return DateTime.now().add(Duration(days: n));
    }
    final date = RegExp(
      r'(?<y>\d{4})-(?<m>\d{1,2})-(?<d>\d{1,2})',
    ).firstMatch(lower);
    if (date != null) {
      return DateTime(
        int.parse(date.namedGroup('y')!),
        int.parse(date.namedGroup('m')!),
        int.parse(date.namedGroup('d')!),
      );
    }
    return null;
  }

  static String _titleCase(String input) {
    final parts = input
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    return parts
        .map((w) => w.substring(0, 1).toUpperCase() + w.substring(1))
        .join(' ');
  }
}

class _RecipeTemplate {
  const _RecipeTemplate({
    required this.name,
    required this.needs,
    required this.steps,
  });

  final String name;
  final List<String> needs;
  final String steps;
}

class _ParsedPantryUpdate {
  const _ParsedPantryUpdate({required this.items});
  final List<_ParsedItem> items;
}

class _ParsedItem {
  const _ParsedItem({
    required this.name,
    required this.quantity,
    this.expiryDate,
  });
  final String name;
  final String quantity;
  final DateTime? expiryDate;
}

class KitchenPalRoot extends StatelessWidget {
  const KitchenPalRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final state = KitchenPalScope.of(context);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(fade);
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: state.onboardingDone
          ? const KitchenPalHomeShell(key: ValueKey('home'))
          : OnboardingScreen(
              key: const ValueKey('onboarding'),
              onDone: () {
                state.setOnboardingDone(true);
              },
            ),
    );
  }
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              KitchenPalColors.sageLight,
              KitchenPalColors.peachLight,
              KitchenPalColors.lavenderLight,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: KitchenPalColors.surface.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text('🥗', style: TextStyle(fontSize: 28)),
                ),
                const SizedBox(height: 16),
                Text(
                  'Welcome to\nKitchenPal',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  "I’m your friendly personal chef and nutritionist. We’ll keep your pantry fresh, turn what you have into meals, and help you waste less.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: KitchenPalColors.mutedInk,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: const [
                    Expanded(
                      child: _FeatureTile(
                        emoji: '📦',
                        label: 'Track\nPantry',
                        background: KitchenPalColors.sageLight,
                        foreground: KitchenPalColors.sageDark,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _FeatureTile(
                        emoji: '🍳',
                        label: 'Get\nRecipes',
                        background: KitchenPalColors.lavenderLight,
                        foreground: KitchenPalColors.lavenderDark,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _FeatureTile(
                        emoji: '🛒',
                        label: 'Shop\nSmart',
                        background: KitchenPalColors.butterLight,
                        foreground: KitchenPalColors.butterDark,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                FilledButton(
                  onPressed: onDone,
                  style: FilledButton.styleFrom(
                    backgroundColor: KitchenPalColors.sageDark,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Get Started'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: onDone,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: KitchenPalColors.surface.withValues(
                      alpha: 0.75,
                    ),
                    foregroundColor: KitchenPalColors.mutedInk,
                    side: BorderSide(
                      color: KitchenPalColors.ink.withValues(alpha: 0.08),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    minimumSize: const Size.fromHeight(48),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('I already have an account'),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    _Dot(active: true),
                    SizedBox(width: 6),
                    _Dot(),
                    SizedBox(width: 6),
                    _Dot(),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.emoji,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String emoji;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KitchenPalColors.border),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({this.active = false});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: active ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? KitchenPalColors.sageDark : const Color(0xFFC8C2BA),
        borderRadius: BorderRadius.circular(active ? 6 : 99),
      ),
    );
  }
}

class KitchenPalHomeShell extends StatefulWidget {
  const KitchenPalHomeShell({super.key});

  @override
  State<KitchenPalHomeShell> createState() => _KitchenPalHomeShellState();
}

class _KitchenPalHomeShellState extends State<KitchenPalHomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screen = switch (_index) {
      0 => const PantryScreen(),
      1 => const RecipesScreen(),
      2 => const GroceryScreen(),
      _ => const ChatScreen(),
    };

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          final fade = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );
          final slide = Tween<Offset>(
            begin: const Offset(0.02, 0),
            end: Offset.zero,
          ).animate(fade);
          return FadeTransition(
            opacity: fade,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: KeyedSubtree(key: ValueKey(_index), child: screen),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (value) => setState(() => _index = value),
        items: const [
          BottomNavigationBarItem(
            icon: Text('📦', style: TextStyle(fontSize: 18)),
            label: 'Pantry',
          ),
          BottomNavigationBarItem(
            icon: Text('🍳', style: TextStyle(fontSize: 18)),
            label: 'Recipes',
          ),
          BottomNavigationBarItem(
            icon: Text('🛒', style: TextStyle(fontSize: 18)),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Text('💬', style: TextStyle(fontSize: 18)),
            label: 'Chat',
          ),
        ],
      ),
    );
  }
}

class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key});

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen>
    with SingleTickerProviderStateMixin {
  bool _sheetOpen = false;
  late final AnimationController _fabController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  Future<void> _openAddItemSheet() async {
    setState(() => _sheetOpen = true);
    _fabController.forward();

    final nameController = TextEditingController();
    final qtyController = TextEditingController(text: '1');
    DateTime? expiry;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: KitchenPalColors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final state = KitchenPalScope.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
          child: StatefulBuilder(
            builder: (context, setLocalState) {
              Future<void> pickExpiry() async {
                final now = DateTime.now();
                final selected = await showDatePicker(
                  context: context,
                  firstDate: DateTime(now.year, now.month, now.day),
                  lastDate: now.add(const Duration(days: 3650)),
                  initialDate: expiry ?? now.add(const Duration(days: 7)),
                );
                if (selected == null) return;
                setLocalState(() => expiry = selected);
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add an item',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Item name',
                      hintText: 'e.g., Cheddar, Lemons, Eggs',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: qtyController,
                    decoration: const InputDecoration(
                      labelText: 'Quantity / amount',
                      hintText: 'e.g., half a block, 3, 2 cans',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: pickExpiry,
                          child: Text(
                            expiry == null
                                ? 'Add expiry (optional)'
                                : 'Expiry: ${expiry!.year}-${expiry!.month.toString().padLeft(2, '0')}-${expiry!.day.toString().padLeft(2, '0')}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (expiry != null)
                        IconButton(
                          onPressed: () => setLocalState(() => expiry = null),
                          icon: const Icon(Icons.close),
                          tooltip: 'Clear expiry',
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;
                      await state.addPantryItem(
                        name: name,
                        quantity: qtyController.text.trim(),
                        expiryDate: expiry,
                      );
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: KitchenPalColors.sageDark,
                    ),
                    child: const Text('Add to pantry'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    nameController.dispose();
    qtyController.dispose();

    if (!mounted) return;
    setState(() => _sheetOpen = false);
    _fabController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final state = KitchenPalScope.of(context);
    final now = DateTime.now();
    final pantry = state.pantry;

    String emojiFor(String name) {
      final n = name.toLowerCase();
      if (n.contains('milk')) return '🥛';
      if (n.contains('cheddar') || n.contains('cheese')) return '🧀';
      if (n.contains('egg')) return '🥚';
      if (n.contains('broccoli')) return '🥦';
      if (n.contains('spinach')) return '🥬';
      if (n.contains('lemon')) return '🍋';
      if (n.contains('bread')) return '🍞';
      if (n.contains('pasta')) return '🍝';
      if (n.contains('rice')) return '🍚';
      if (n.contains('chicken')) return '🍗';
      if (n.contains('yogurt')) return '🥣';
      if (n.contains('juice')) return '🧃';
      return '🍽️';
    }

    PantryBadge badgeFor(PantryStockItem item) {
      final days = item.daysLeft(now: now);
      if (days == null) return PantryBadge.fresh;
      if (days <= 1) return PantryBadge.urgent;
      if (days <= 3) return PantryBadge.soon;
      return PantryBadge.fresh;
    }

    String detailFor(PantryStockItem item) {
      final days = item.daysLeft(now: now);
      final freshness = days == null
          ? 'freshness unknown'
          : (days < 0)
          ? 'likely past its best date'
          : (days == 0)
          ? 'best used today'
          : (days == 1)
          ? 'good for about 1 more day'
          : (days <= 21)
          ? 'good for about $days more days'
          : 'good for a while';
      final note = item.expiryDate == null && item.estimatedExpiryDate != null
          ? ' (estimated)'
          : '';
      return '${item.quantity} · $freshness$note';
    }

    String categoryTitleFor(String name) {
      final c = KitchenPalAssistantEngine.categorizeGrocery(name);
      return switch (c) {
        GroceryCategory.produce => '🥬 Produce',
        GroceryCategory.dairy => '🥛 Dairy',
        GroceryCategory.proteins => '🍖 Proteins',
        GroceryCategory.grains => '🌾 Grains',
        GroceryCategory.pantry => '🧂 Pantry',
        GroceryCategory.frozen => '🧊 Frozen',
        GroceryCategory.beverages => '🥤 Beverages',
        GroceryCategory.other => '📦 Other',
      };
    }

    final byCategory = <String, List<PantryItem>>{};
    for (final p in pantry) {
      final title = categoryTitleFor(p.name);
      byCategory
          .putIfAbsent(title, () => [])
          .add(
            PantryItem(
              id: p.id,
              emoji: emojiFor(p.name),
              name: p.name,
              detail: detailFor(p),
              badge: badgeFor(p),
            ),
          );
    }

    final groups =
        byCategory.entries
            .map((e) => PantryGroup(title: e.key, items: e.value))
            .toList(growable: false)
          ..sort((a, b) => a.title.compareTo(b.title));

    final expiringSoon =
        pantry
            .where(
              (e) =>
                  (e.daysLeft(now: now) ?? 999) >= 0 &&
                  (e.daysLeft(now: now) ?? 999) <= 3,
            )
            .toList(growable: false)
          ..sort(
            (a, b) => (a.daysLeft(now: now) ?? 999).compareTo(
              b.daysLeft(now: now) ?? 999,
            ),
          );

    final totalCount = pantry.length;
    final expiringCount = expiringSoon.length;

    return SafeArea(
      child: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                color: KitchenPalColors.sageLight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good Morning',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: KitchenPalColors.sageDark,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Your Pantry',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$totalCount items · $expiringCount expiring soon',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: KitchenPalColors.mutedInk,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            value: '$totalCount',
                            label: 'Total items',
                            color: KitchenPalColors.sageDark,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            value: '$expiringCount',
                            label: 'Expiring',
                            color: KitchenPalColors.peachDark,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            value: '3',
                            label: 'Recipes',
                            color: KitchenPalColors.lavenderDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (expiringSoon.isNotEmpty)
                _AlertStrip(
                  emoji: '⏳',
                  message:
                      '${expiringSoon.first.name} · ${expiringSoon.first.daysLeft(now: now) == 0 ? 'best used today' : 'expires in ${expiringSoon.first.daysLeft(now: now)} day(s)'}',
                  background: KitchenPalColors.peachLight,
                  border: KitchenPalColors.peachDark,
                  foreground: KitchenPalColors.peachDark,
                )
              else
                const _AlertStrip(
                  emoji: '✨',
                  message:
                      'Nothing urgent right now — nice work staying ahead.',
                  background: KitchenPalColors.skyLight,
                  border: KitchenPalColors.skyDark,
                  foreground: KitchenPalColors.skyDark,
                ),
              const SizedBox(height: 8),
              if (pantry.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Text(
                    'Add a few items to get started — I’ll estimate freshness, flag expiring food, and suggest meals.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: KitchenPalColors.mutedInk,
                      height: 1.5,
                    ),
                  ),
                ),
              for (final group in groups) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                  child: Text(
                    group.title,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: KitchenPalColors.mutedInk,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    children: [
                      for (var i = 0; i < group.items.length; i++) ...[
                        Dismissible(
                          key: ValueKey('pantry-${group.items[i].id}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            padding: const EdgeInsets.only(right: 18),
                            alignment: Alignment.centerRight,
                            decoration: BoxDecoration(
                              color: KitchenPalColors.roseLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.delete_outline,
                              color: KitchenPalColors.roseDark,
                            ),
                          ),
                          confirmDismiss: (direction) async => true,
                          onDismissed: (direction) async {
                            await state.removePantryItem(group.items[i].id);
                          },
                          child: _PantryRow(item: group.items[i]),
                        ),
                        if (i != group.items.length - 1)
                          const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 88),
            ],
          ),
          Positioned(
            right: 16,
            bottom: 20,
            child: _FabButton(
              controller: _fabController,
              onPressed: _openAddItemSheet,
              isOpen: _sheetOpen,
            ),
          ),
        ],
      ),
    );
  }
}

class _FabButton extends StatelessWidget {
  const _FabButton({
    required this.controller,
    required this.onPressed,
    required this.isOpen,
  });

  final AnimationController controller;
  final VoidCallback onPressed;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(controller.value);
        final angle = (math.pi / 4) * t;
        return Transform.rotate(angle: angle, child: child);
      },
      child: Material(
        color: KitchenPalColors.sageDark,
        borderRadius: BorderRadius.circular(14),
        elevation: 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Text(
                isOpen ? '×' : '+',
                style: const TextStyle(
                  fontSize: 26,
                  color: Colors.white,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: KitchenPalColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KitchenPalColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: KitchenPalColors.mutedInk),
          ),
        ],
      ),
    );
  }
}

class _AlertStrip extends StatelessWidget {
  const _AlertStrip({
    required this.emoji,
    required this.message,
    required this.background,
    required this.border,
    required this.foreground,
  });

  final String emoji;
  final String message;
  final Color background;
  final Color border;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(12),
          bottomRight: Radius.circular(12),
          bottomLeft: Radius.circular(10),
        ),
        border: Border(left: BorderSide(color: border, width: 3)),
      ),
      child: Text(
        '$emoji  $message',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

enum PantryBadge { fresh, soon, urgent }

class PantryItem {
  const PantryItem({
    required this.id,
    required this.emoji,
    required this.name,
    required this.detail,
    required this.badge,
  });

  final String id;
  final String emoji;
  final String name;
  final String detail;
  final PantryBadge badge;
}

class PantryGroup {
  PantryGroup({required this.title, required this.items});

  final String title;
  final List<PantryItem> items;
}

class _PantryRow extends StatelessWidget {
  const _PantryRow({required this.item});

  final PantryItem item;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label, pulse) = switch (item.badge) {
      PantryBadge.fresh => (
        KitchenPalColors.mintLight,
        KitchenPalColors.mintDark,
        'Fresh',
        false,
      ),
      PantryBadge.soon => (
        KitchenPalColors.butterLight,
        KitchenPalColors.butterDark,
        'Soon',
        false,
      ),
      PantryBadge.urgent => (
        KitchenPalColors.roseLight,
        KitchenPalColors.roseDark,
        'Urgent',
        true,
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(item.emoji, style: const TextStyle(fontSize: 16)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 1),
                Text(
                  item.detail,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: KitchenPalColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _StatusBadge(
            label: label,
            background: bg,
            foreground: fg,
            pulse: pulse,
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatefulWidget {
  const _StatusBadge({
    required this.label,
    required this.background,
    required this.foreground,
    required this.pulse,
  });

  final String label;
  final Color background;
  final Color foreground;
  final bool pulse;

  @override
  State<_StatusBadge> createState() => _StatusBadgeState();
}

class _StatusBadgeState extends State<_StatusBadge>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.pulse) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 4000),
      )..repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _StatusBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pulse == widget.pulse) return;

    if (!widget.pulse) {
      _controller?.dispose();
      _controller = null;
      return;
    }

    _controller?.dispose();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();
  }

  @override
  void deactivate() {
    _controller?.stop();
    super.deactivate();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: widget.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        widget.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: widget.foreground,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );

    if (!widget.pulse) return badge;
    final controller = _controller;
    if (controller == null) return badge;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = controller.value;
        final phase = (t < 0.15)
            ? (t / 0.15)
            : (t < 0.3)
            ? (1 - (t - 0.15) / 0.15)
            : 0.0;
        final scale = 1 + (0.05 * Curves.easeInOut.transform(phase));
        final opacity = 1 - (0.18 * Curves.easeInOut.transform(phase));
        return Opacity(
          opacity: opacity,
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: badge,
    );
  }
}

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cards = <RecipeCardData>[
      const RecipeCardData(
        emoji: '🍝',
        title: 'Lemon Pasta with Cheese',
        meta: '20 min · Easy · 2 servings',
        tags: [
          RecipeTag(
            label: 'Lemon',
            background: KitchenPalColors.butterLight,
            foreground: KitchenPalColors.butterDark,
          ),
          RecipeTag(
            label: 'Cheddar',
            background: KitchenPalColors.roseLight,
            foreground: KitchenPalColors.roseDark,
          ),
          RecipeTag(
            label: '+ 2 pantry',
            background: KitchenPalColors.mintLight,
            foreground: KitchenPalColors.mintDark,
          ),
        ],
        thumbBackground: KitchenPalColors.peachLight,
      ),
      const RecipeCardData(
        emoji: '🥣',
        title: 'Broccoli & Milk Soup',
        meta: '30 min · Easy · 3 servings',
        tags: [
          RecipeTag(
            label: 'Broccoli',
            background: KitchenPalColors.mintLight,
            foreground: KitchenPalColors.mintDark,
          ),
          RecipeTag(
            label: 'Milk',
            background: KitchenPalColors.skyLight,
            foreground: KitchenPalColors.skyDark,
          ),
          RecipeTag(
            label: '+ 1 to buy',
            background: KitchenPalColors.lavenderLight,
            foreground: KitchenPalColors.lavenderDark,
          ),
        ],
        thumbBackground: KitchenPalColors.mintLight,
      ),
    ];

    return SafeArea(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            color: KitchenPalColors.lavenderLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cook Tonight',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  "Using what’s in your pantry · sorted by freshness",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: KitchenPalColors.mutedInk,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Pill(
                      label: '⚡ Use soon',
                      background: KitchenPalColors.roseLight,
                      foreground: KitchenPalColors.roseDark,
                    ),
                    _Pill(
                      label: '✓ Pantry-ready',
                      background: KitchenPalColors.mintLight,
                      foreground: KitchenPalColors.mintDark,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Uses your expiring items first',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: KitchenPalColors.mutedInk,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final card in cards) _RecipeCard(data: card),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                backgroundColor: KitchenPalColors.lavenderDark,
              ),
              child: const Text('View all 5 recipes →'),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: KitchenPalColors.border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class RecipeCardData {
  const RecipeCardData({
    required this.emoji,
    required this.title,
    required this.meta,
    required this.tags,
    required this.thumbBackground,
  });

  final String emoji;
  final String title;
  final String meta;
  final List<RecipeTag> tags;
  final Color thumbBackground;
}

class RecipeTag {
  const RecipeTag({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.data});

  final RecipeCardData data;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 90,
            decoration: BoxDecoration(
              color: data.thumbBackground,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            alignment: Alignment.center,
            child: Text(data.emoji, style: const TextStyle(fontSize: 34)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  data.meta,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: KitchenPalColors.mutedInk,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final tag in data.tags)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: tag.background,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tag.label,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: tag.foreground,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GroceryScreen extends StatelessWidget {
  const GroceryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = KitchenPalScope.of(context);
    final items = state.grocery;

    String titleFor(GroceryCategory c) => switch (c) {
      GroceryCategory.produce => '🥬 Produce',
      GroceryCategory.dairy => '🥛 Dairy',
      GroceryCategory.proteins => '🍖 Proteins',
      GroceryCategory.grains => '🌾 Grains',
      GroceryCategory.pantry => '🧂 Pantry',
      GroceryCategory.frozen => '🧊 Frozen',
      GroceryCategory.beverages => '🥤 Beverages',
      GroceryCategory.other => '📦 Other',
    };

    final urgent = items.where((e) => !e.done && e.priority < 10).length;
    final done = items.where((e) => e.done).length;
    final restock = items.where((e) => !e.done && e.priority >= 10).length;

    final grouped = <GroceryCategory, List<GroceryItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    return SafeArea(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            color: KitchenPalColors.butterLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shopping List',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${items.length} items · $urgent urgent restocks',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: KitchenPalColors.mutedInk,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Pill(
                      label: '🔴 $urgent Urgent',
                      background: KitchenPalColors.roseLight,
                      foreground: KitchenPalColors.roseDark,
                    ),
                    _Pill(
                      label: '⚡ $restock Restock',
                      background: KitchenPalColors.butterLight,
                      foreground: KitchenPalColors.butterDark,
                    ),
                    _Pill(
                      label: '✓ $done Done',
                      background: KitchenPalColors.mintLight,
                      foreground: KitchenPalColors.mintDark,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final entry in grouped.entries)
            _GrocerySection(
              title: titleFor(entry.key),
              items: entry.value,
              onToggle: (id) async {
                await state.toggleGroceryDone(id);
                HapticFeedback.lightImpact();
              },
            ),
          const SizedBox(height: 84),
        ],
      ),
    );
  }
}

class _GrocerySection extends StatelessWidget {
  const _GrocerySection({
    required this.title,
    required this.items,
    required this.onToggle,
  });

  final String title;
  final List<GroceryItem> items;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: KitchenPalColors.mutedInk,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 6),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  _GroceryRow(
                    item: items[i],
                    onTap: () => onToggle(items[i].id),
                  ),
                  if (i != items.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroceryRow extends StatelessWidget {
  const _GroceryRow({required this.item, required this.onTap});

  final GroceryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = item.done;
    final nameStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: done ? KitchenPalColors.mutedInk : KitchenPalColors.ink,
      decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
    );

    final (priorityLabel, priorityBg, priorityFg) = done
        ? ('Got it', KitchenPalColors.mintLight, KitchenPalColors.mintDark)
        : (item.priority < 10)
        ? ('Urgent', KitchenPalColors.roseLight, KitchenPalColors.roseDark)
        : (
            'Restock',
            KitchenPalColors.butterLight,
            KitchenPalColors.butterDark,
          );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            _AnimatedCheck(done: done),
            const SizedBox(width: 10),
            Expanded(child: Text(item.name, style: nameStyle)),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: priorityBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                priorityLabel,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: priorityFg,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedCheck extends StatelessWidget {
  const _AnimatedCheck({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
      scale: done ? 1.05 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: done ? KitchenPalColors.mint : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: done ? KitchenPalColors.mintDark : const Color(0xFFC8C2BA),
            width: 1.6,
          ),
        ),
        alignment: Alignment.center,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: done ? 1 : 0,
          child: Icon(Icons.check, size: 14, color: KitchenPalColors.mintDark),
        ),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send(BuildContext context, String text) async {
    final state = KitchenPalScope.of(context);
    await state.handleUserChat(text);
    _controller.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = KitchenPalScope.of(context);
    final messages = state.messages;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KitchenPal',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Warm, practical help — waste less, eat well.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: KitchenPalColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: KitchenPalColors.sageLight,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: KitchenPalColors.border),
                  ),
                  child: Text(
                    '${state.pantry.length} items',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: KitchenPalColors.sageDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final m = messages[index];
                final isUser = m.role == KitchenPalRole.user;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: _ChatBubble(isUser: isUser, text: m.text),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.tonal(
                  onPressed: () => _send(context, 'What can I cook?'),
                  style: FilledButton.styleFrom(
                    backgroundColor: KitchenPalColors.lavenderLight,
                    foregroundColor: KitchenPalColors.lavenderDark,
                  ),
                  child: const Text('Give me recipes'),
                ),
                FilledButton.tonal(
                  onPressed: () => _send(context, 'What should I buy?'),
                  style: FilledButton.styleFrom(
                    backgroundColor: KitchenPalColors.skyLight,
                    foregroundColor: KitchenPalColors.skyDark,
                  ),
                  child: const Text('Build grocery list'),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            decoration: const BoxDecoration(
              color: KitchenPalColors.surface,
              border: Border(top: BorderSide(color: KitchenPalColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (value) => _send(context, value),
                    decoration: InputDecoration(
                      hintText: 'Tell me what you have…',
                      filled: true,
                      fillColor: KitchenPalColors.cream,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: KitchenPalColors.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: KitchenPalColors.border,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () => _send(context, _controller.text),
                  style: FilledButton.styleFrom(
                    backgroundColor: KitchenPalColors.sageDark,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(48, 48),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Icon(Icons.send_rounded, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.isUser, required this.text});

  final bool isUser;
  final String text;

  @override
  Widget build(BuildContext context) {
    final bg = isUser
        ? KitchenPalColors.sageLight
        : KitchenPalColors.lavenderLight;
    final fg = isUser ? KitchenPalColors.ink : KitchenPalColors.ink;
    final align = isUser ? Alignment.centerRight : Alignment.centerLeft;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(6),
      bottomRight: isUser
          ? const Radius.circular(6)
          : const Radius.circular(16),
    );

    return Align(
      alignment: align,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            border: Border.all(color: KitchenPalColors.border),
          ),
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: fg, height: 1.45),
          ),
        ),
      ),
    );
  }
}
