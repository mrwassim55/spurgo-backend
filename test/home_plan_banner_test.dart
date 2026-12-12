import 'package:flutter_test/flutter_test.dart';
import 'package:spurgo/features/auth/models/user_model.dart';
import 'package:spurgo/features/home/screens/home_screen.dart';

UserModel _user({String role = 'customer', DateTime? trialEndsAt, int paid = 0, int credits = 0}) => UserModel(
      id: 'u1',
      email: 'c@spurgo.io',
      fullName: 'C',
      role: role,
      points: 0,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      trialEndsAt: trialEndsAt,
      paidSearches: paid,
      searchCredits: credits,
    );

void main() {
  final now = DateTime(2026, 6, 10, 12);
  final expiredRecently = now.subtract(const Duration(hours: 1));
  final expiredThreeDaysAgo = now.subtract(const Duration(days: 3));
  final expiredOverThreeDaysAgo = now.subtract(const Duration(days: 3, minutes: 1));
  final future = now.add(const Duration(hours: 1));

  test('home plan banner follows trial, 3-day upgrade window, and paid-search state', () {
    expect(HomeScreen.planBannerFor(null, now: now), PlanBanner.none);
    expect(HomeScreen.planBannerFor(_user(role: 'supplier', trialEndsAt: expiredRecently), now: now), PlanBanner.none);
    expect(HomeScreen.planBannerFor(_user(trialEndsAt: future), now: now), PlanBanner.trial);
    expect(HomeScreen.planBannerFor(_user(trialEndsAt: expiredRecently), now: now), PlanBanner.upgrade);
    expect(HomeScreen.planBannerFor(_user(trialEndsAt: expiredThreeDaysAgo), now: now), PlanBanner.upgrade);
    expect(HomeScreen.planBannerFor(_user(trialEndsAt: expiredOverThreeDaysAgo), now: now), PlanBanner.choosePlan);
    expect(HomeScreen.planBannerFor(_user(), now: now), PlanBanner.choosePlan); // legacy accounts without trialEndsAt
    expect(HomeScreen.planBannerFor(_user(trialEndsAt: expiredRecently, paid: 2, credits: 1), now: now), PlanBanner.none);
    expect(HomeScreen.planBannerFor(_user(trialEndsAt: expiredRecently, paid: 2), now: now), PlanBanner.choosePlan);
  });
}
