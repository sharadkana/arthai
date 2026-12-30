import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Handles Firebase Spark Authentication and UID-scoped Firestore sync.
/// Gracefully degrades to local-only mode if Firebase is not yet configured
/// or if the user is offline. Never throws unhandled exceptions to UI.
class FirebaseSyncService {
  FirebaseSyncService._();
  static final FirebaseSyncService instance = FirebaseSyncService._();

  bool _initialized = false;
  bool get isFirebaseReady => _initialized;

  Future<void> tryInitialize() async {
    if (_initialized) return;
    try {
      if (Firebase.apps.isNotEmpty) {
        _initialized = true;
        return;
      }
      // On Android with google-services.json, default initializeApp() works.
      // On Web without firebase_options.dart, this catches cleanly and stays local-first.
      await Firebase.initializeApp();
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  User? get currentUser {
    if (!_initialized) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<String?> signInWithEmail(String email, String password) async {
    if (!_initialized) {
      return 'Firebase is not configured yet for this build. Running in local-first offline mode.';
    }
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Authentication failed.';
    } catch (e) {
      return 'Sign-in error: $e';
    }
  }

  Future<String?> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    if (!_initialized) {
      return 'Firebase is not configured yet for this build. Running in local-first offline mode.';
    }
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user?.uid;
      if (uid != null) {
        await cred.user?.updateDisplayName(displayName.trim());
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'displayName': displayName.trim(),
          'email': email.trim(),
          'currency': 'INR',
          'timezone': 'Asia/Kolkata',
          'schemaVersion': 1,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Registration failed.';
    } catch (e) {
      return 'Registration error: $e';
    }
  }

  Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
  }

  Future<void> pushDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    final user = currentUser;
    if (!_initialized || user == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection(collection)
          .doc(docId)
          .set(data, SetOptions(merge: true));
    } catch (_) {
      // Preserves local pending state on quota/offline errors
    }
  }

  Future<void> deleteDocument({
    required String collection,
    required String docId,
  }) async {
    final user = currentUser;
    if (!_initialized || user == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection(collection)
          .doc(docId)
          .delete();
    } catch (_) {}
  }

  Future<void> deleteAllCloudUserData() async {
    final user = currentUser;
    if (!_initialized || user == null) return;
    const collections = [
      'accounts',
      'transactions',
      'budgets',
      'recurring_rules',
      'liabilities',
      'assets',
      'investments',
      'goals',
      'recommendations',
      'audit_logs',
    ];
    for (final col in collections) {
      try {
        final snap = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection(col)
            .limit(200)
            .get();
        for (final doc in snap.docs) {
          await doc.reference.delete();
        }
      } catch (_) {}
    }
  }
}
