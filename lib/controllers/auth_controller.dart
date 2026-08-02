import 'package:ecommerce_app/screen/auth%20flow/signin_screen.dart';
import 'package:ecommerce_app/service/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/user_model.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();
  final GetStorage _storage = GetStorage();

  final Rx<UserModel?> userModel = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isAuthReady = false.obs;

  static const String _adminEmail = 'jaintkumar69@gmail.com';

  UserModel? get user => userModel.value;
  bool get isLoggedIn => userModel.value != null;
  bool get isAdmin => userModel.value?.isAdmin ?? false;
  bool get isFirstTime => _storage.read('isFirstTime') ?? true;

  @override
  void onInit() {
    super.onInit();
    _authService.authStateChanges.listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      userModel.value = null;
    } else {
      final profile = await _authService.fetchUserProfile(firebaseUser.uid);
      if (profile != null &&
          profile.email.trim().toLowerCase() == _adminEmail.toLowerCase()) {
        userModel.value = UserModel(
          uid: profile.uid,
          name: profile.name.isEmpty ? 'Admin' : profile.name,
          email: profile.email,
          phone: profile.phone,
          avatarUrl: profile.avatarUrl,
          role: 'admin',
        );
      } else {
        userModel.value = profile;
      }
    }
    isAuthReady.value = true;
  }

  // ── SIGN UP ───────────────────────────────────────────────────────────────
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      final user =
          await _authService.signUp(name: name, email: email, password: password);
      userModel.value = user;
      _storage.write('isFirstTime', false);
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Sign Up Failed', _authErrorMessage(e.code),
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ── SIGN IN ───────────────────────────────────────────────────────────────
  Future<bool> signIn({required String email, required String password}) async {
    isLoading.value = true;
    try {
      final user =
          await _authService.signIn(email: email, password: password);
      if (user == null) return false;

      if (email.trim().toLowerCase() == _adminEmail.toLowerCase()) {
        userModel.value = UserModel(
          uid: user.uid,
          name: user.name.isEmpty ? 'Admin' : user.name,
          email: user.email,
          phone: user.phone,
          avatarUrl: user.avatarUrl,
          role: 'admin',
        );
      } else {
        userModel.value = user;
      }

      _storage.write('isFirstTime', false);
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Sign In Failed', _authErrorMessage(e.code),
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ── SIGN OUT ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    await _authService.signOut();
    userModel.value = null;
    Get.offAll(() => SignInScreen());
  }

  // ── FORGOT PASSWORD ───────────────────────────────────────────────────────
  Future<bool> sendPasswordReset(String email) async {
    isLoading.value = true;
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', _authErrorMessage(e.code),
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ── UPDATE PROFILE ────────────────────────────────────────────────────────
  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (user == null) return;
    isLoading.value = true;
    try {
      await _authService.updateProfile(uid: user!.uid, data: data);
      final updated = await _authService.fetchUserProfile(user!.uid);
      userModel.value = updated;
      Get.snackbar('Success', 'Profile updated successfully',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ── CHANGE PASSWORD ───────────────────────────────────────────────────────
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    isLoading.value = true;
    try {
      await _authService.changePassword(
          currentPassword: currentPassword, newPassword: newPassword);
      Get.snackbar('Success', 'Password changed successfully',
          snackPosition: SnackPosition.BOTTOM);
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', _authErrorMessage(e.code),
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ── ERROR MESSAGES ────────────────────────────────────────────────────────
  String _authErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}