import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';

class CategoryService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _cats => _db.collection('categories');
  CollectionReference get _subs => _db.collection('subcategories');
  CollectionReference get _types => _db.collection('types');

  // ── Stream main categories ────────────────────────────────────────────────
  Stream<List<CategoryModel>> streamCategories() {
    return _cats
        .orderBy('order')
        .snapshots()
        .map((s) => s.docs.map(CategoryModel.fromFirestore).toList());
  }

  // ── Stream subcategories for a parent ─────────────────────────────────────
  Stream<List<SubCategoryModel>> streamSubCategories(String parentId) {
    return _subs
        .where('parentId', isEqualTo: parentId)
        .orderBy('order')
        .snapshots()
        .map((s) => s.docs.map(SubCategoryModel.fromFirestore).toList());
  }

  // ── Stream all subcategories ────────────────────────────────────────────────
  Stream<List<SubCategoryModel>> streamAllSubCategories() {
    // ✅ No orderBy here to avoid composite index requirement
    return _subs.snapshots().map(
      (s) => s.docs.map(SubCategoryModel.fromFirestore).toList(),
    );
  }

  // ── Stream types for a parent subcategory ───────────────────────────────────
  Stream<List<TypeModel>> streamTypes(String subCategoryId) {
    return _types
        .where('parentId', isEqualTo: subCategoryId)
        .orderBy('order')
        .snapshots()
        .map((s) => s.docs.map(TypeModel.fromFirestore).toList());
  }

  // ── Stream all types ──────────────────────────────────────────────────────
  Stream<List<TypeModel>> streamAllTypes() {
    // ✅ No orderBy here to avoid composite index requirement
    return _types.snapshots().map(
      (s) => s.docs.map(TypeModel.fromFirestore).toList(),
    );
  }

  // ── Add category ───────────────────────────────────────────────────────────
  Future<String> addCategory(CategoryModel cat) async {
    final ref = await _cats.add(cat.toFirestore());
    return ref.id;
  }

  // ── Update category ────────────────────────────────────────────────────────
  Future<void> updateCategory(String id, Map<String, dynamic> data) =>
      _cats.doc(id).update(data);

  // ── Delete category + all subcategories + all their types ──────────────────
  Future<void> deleteCategory(String id) async {
    final batch = _db.batch();
    batch.delete(_cats.doc(id));

    final subs = await _subs.where('parentId', isEqualTo: id).get();
    for (final doc in subs.docs) {
      batch.delete(doc.reference);
      final types = await _types.where('parentId', isEqualTo: doc.id).get();
      for (final t in types.docs) {
        batch.delete(t.reference);
      }
    }
    await batch.commit();
  }

  // ── Add subcategory ────────────────────────────────────────────────────────
  Future<String> addSubCategory(SubCategoryModel sub) async {
    final ref = await _subs.add(sub.toFirestore());
    return ref.id;
  }

  // ── Update subcategory ─────────────────────────────────────────────────────
  Future<void> updateSubCategory(String id, Map<String, dynamic> data) =>
      _subs.doc(id).update(data);

  // ── Delete subcategory + all its types ──────────────────────────────────────
  Future<void> deleteSubCategory(String id) async {
    final batch = _db.batch();
    batch.delete(_subs.doc(id));
    final types = await _types.where('parentId', isEqualTo: id).get();
    for (final t in types.docs) {
      batch.delete(t.reference);
    }
    await batch.commit();
  }

  // ── Add type ───────────────────────────────────────────────────────────────
  Future<String> addType(TypeModel type) async {
    final ref = await _types.add(type.toFirestore());
    return ref.id;
  }

  // ── Update type ────────────────────────────────────────────────────────────
  Future<void> updateType(String id, Map<String, dynamic> data) =>
      _types.doc(id).update(data);

  // ── Delete type ────────────────────────────────────────────────────────────
  Future<void> deleteType(String id) => _types.doc(id).delete();

  // ── Seed defaults if collections are empty ─────────────────────────────────
  Future<void> seedDefaultsIfEmpty() async {
    try {
      final snap = await _cats.limit(1).get();
      if (snap.docs.isNotEmpty) {
        // Already seeded once — still try to add any newer default
        // subcategories/types (e.g. Watches under Women) without
        // touching anything the admin already customized.
        await seedAdditionalDefaults();
        return;
      }

      final defaults = [
        {
          'name': 'Men',
          'icon': '👔',
          'order': 0,
          'subs': [
            {'name': 'Clothes', 'icon': '👕'},
            {'name': 'Shoes', 'icon': '👟'},
            {'name': 'Slippers', 'icon': '🥿'},
            {'name': 'Watches', 'icon': '⌚'},
            {'name': 'Bags', 'icon': '👜'},
          ],
        },
        {
          'name': 'Women',
          'icon': '👗',
          'order': 1,
          'subs': [
            {'name': 'Clothes', 'icon': '👗'},
            {'name': 'Makeup', 'icon': '💄'},
            {'name': 'Shoes', 'icon': '👠'},
            {'name': 'Slippers', 'icon': '🥿'},
            {'name': 'Bags', 'icon': '👛'},
            {'name': 'Jewellery', 'icon': '💍'},
            {'name': 'Watches', 'icon': '⌚'},
          ],
        },
        {
          'name': 'Children',
          'icon': '🧒',
          'order': 2,
          'subs': [
            {'name': 'Clothes', 'icon': '👕'},
            {'name': 'Shoes', 'icon': '👟'},
            {'name': 'Toys', 'icon': '🧸'},
            {'name': 'School Bags', 'icon': '🎒'},
          ],
        },
        {
          'name': 'Teenagers',
          'icon': '🧑',
          'order': 3,
          'subs': [
            {'name': 'Clothes', 'icon': '🧥'},
            {'name': 'Shoes', 'icon': '👟'},
            {'name': 'Accessories', 'icon': '🕶️'},
            {'name': 'Sports', 'icon': '⚽'},
          ],
        },
      ];

      for (final cat in defaults) {
        final catRef = _cats.doc();
        await catRef.set({
          'name': cat['name'],
          'icon': cat['icon'],
          'order': cat['order'],
          'createdAt': FieldValue.serverTimestamp(),
        });
        final subList = cat['subs'] as List<Map<String, String>>;
        for (int i = 0; i < subList.length; i++) {
          await _subs.add({
            'parentId': catRef.id,
            'name': subList[i]['name'],
            'icon': subList[i]['icon'],
            'order': i,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      // Add the type-level defaults (Shirts, Pants, Nike, etc.)
      await seedAdditionalDefaults();
    } catch (e) {
      print('[CategoryService] seedDefaultsIfEmpty error: $e');
    }
  }

  // ── Desired subcategories + types per main category ─────────────────────────
  // Used by seedAdditionalDefaults(). Safe to run repeatedly — only adds
  // what's missing, never duplicates or overwrites existing data.
  static final Map<String, List<Map<String, dynamic>>> _desiredStructure = {
    'Men': [
      {
        'name': 'Clothes',
        'icon': '👕',
        'types': ['Shirts', 'Pants', 'Shalwar Kameez', 'Shorts', 'T-Shirts'],
      },
      {
        'name': 'Shoes',
        'icon': '👟',
        'types': ['Nike', 'Jogging Shoes', 'Formal Shoes', 'Sneakers'],
      },
      {'name': 'Slippers', 'icon': '🥿', 'types': []},
      {
        'name': 'Watches',
        'icon': '⌚',
        'types': ['Analog', 'Digital', 'Smart Watch'],
      },
      {'name': 'Bags', 'icon': '👜', 'types': []},
    ],
    'Women': [
      {
        'name': 'Clothes',
        'icon': '👗',
        'types': [
          'Shirts',
          'Pants',
          'Shalwar Kameez',
          'Shorts',
          'Dresses',
          'Abayas',
        ],
      },
      {'name': 'Makeup', 'icon': '💄', 'types': []},
      {
        'name': 'Shoes',
        'icon': '👠',
        'types': ['Heels', 'Sneakers', 'Sandals', 'Flats'],
      },
      {'name': 'Slippers', 'icon': '🥿', 'types': []},
      {
        'name': 'Bags',
        'icon': '👛',
        'types': ['Handbags', 'Clutches', 'Tote Bags'],
      },
      {
        'name': 'Jewellery',
        'icon': '💍',
        'types': ['Necklace', 'Earrings', 'Rings', 'Bracelets'],
      },
      {
        'name': 'Watches',
        'icon': '⌚',
        'types': ['Analog', 'Digital', 'Smart Watch'],
      },
    ],
    'Children': [
      {
        'name': 'Clothes',
        'icon': '👕',
        'types': ['Shirts', 'Pants', 'Shorts'],
      },
      {
        'name': 'Shoes',
        'icon': '👟',
        'types': ['Sneakers', 'Sandals'],
      },
      {'name': 'Toys', 'icon': '🧸', 'types': []},
      {'name': 'School Bags', 'icon': '🎒', 'types': []},
    ],
    'Teenagers': [
      {
        'name': 'Clothes',
        'icon': '🧥',
        'types': ['Shirts', 'Pants', 'Shorts', 'Hoodies'],
      },
      {
        'name': 'Shoes',
        'icon': '👟',
        'types': ['Sneakers', 'Sports Shoes'],
      },
      {'name': 'Accessories', 'icon': '🕶️', 'types': []},
      {'name': 'Sports', 'icon': '⚽', 'types': []},
    ],
  };

  // ── Idempotent sync: adds any missing default subcategories/types ──────────
  // Only adds subcategories under main categories that ALREADY exist.
  // Never deletes or modifies anything the admin already created/changed.
  Future<void> seedAdditionalDefaults() async {
    try {
      final catsSnap = await _cats.get();
      final catIdByName = <String, String>{};
      for (final doc in catsSnap.docs) {
        final d = doc.data() as Map<String, dynamic>;
        final name = d['name'] as String? ?? '';
        if (name.isNotEmpty) catIdByName[name] = doc.id;
      }

      for (final entry in _desiredStructure.entries) {
        final catName = entry.key;
        final catId = catIdByName[catName];
        if (catId == null) continue; // category not present — skip

        final subsSnap = await _subs.where('parentId', isEqualTo: catId).get();
        final subIdByName = <String, String>{};
        int maxOrder = -1;
        for (final doc in subsSnap.docs) {
          final d = doc.data() as Map<String, dynamic>;
          subIdByName[d['name'] as String? ?? ''] = doc.id;
          final o = (d['order'] ?? 0) as int;
          if (o > maxOrder) maxOrder = o;
        }

        for (final subDef in entry.value) {
          final subName = subDef['name'] as String;
          final subIcon = subDef['icon'] as String;
          final types = (subDef['types'] as List).cast<String>();

          String subId;
          if (subIdByName.containsKey(subName)) {
            subId = subIdByName[subName]!;
          } else {
            maxOrder++;
            final ref = await _subs.add({
              'parentId': catId,
              'name': subName,
              'icon': subIcon,
              'order': maxOrder,
              'createdAt': FieldValue.serverTimestamp(),
            });
            subId = ref.id;
          }

          if (types.isEmpty) continue;

          final typesSnap = await _types
              .where('parentId', isEqualTo: subId)
              .get();
          final existingTypeNames = typesSnap.docs
              .map((d) => (d.data() as Map)['name'] as String? ?? '')
              .toSet();

          int typeOrder = typesSnap.docs.length;
          for (final typeName in types) {
            if (existingTypeNames.contains(typeName)) continue;
            await _types.add({
              'parentId': subId,
              'name': typeName,
              'icon': '🏷️',
              'order': typeOrder,
              'createdAt': FieldValue.serverTimestamp(),
            });
            typeOrder++;
          }
        }
      }
    } catch (e) {
      print('[CategoryService] seedAdditionalDefaults error: $e');
    }
  }
}
