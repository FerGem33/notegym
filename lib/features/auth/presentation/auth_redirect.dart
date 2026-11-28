import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/features/auth/domain/app_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _signedOutRoutes = {Routes.login, Routes.register, Routes.resetPassword};

/// Where to send [path], or null to stay. This is navigation only: Firestore
/// security rules are what protect data.
String? authRedirect({
  required AsyncValue<AppUser?> session,
  required bool registering,
  required String path,
}) {
  // Not restored yet, or it failed: wait on the splash screen.
  if (!session.hasValue) {
    return path == Routes.splash ? null : Routes.splash;
  }
  if (registering) return null;

  final signedIn = session.value != null;
  final onSignedOutRoute = _signedOutRoutes.contains(path);
  if (!signedIn) return onSignedOutRoute ? null : Routes.login;
  return onSignedOutRoute || path == Routes.splash ? Routes.learn : null;
}
