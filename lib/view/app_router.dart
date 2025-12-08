import 'package:depd_mvvm_2025/view/pages/main_wrappers.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:depd_mvvm_2025/view/pages/pages.dart'; // Sesuaikan import Anda

final GoRouter router = GoRouter(
  initialLocation: '/', 
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainWrapper(navigationShell: navigationShell);
      },
      branches: [
        // BRANCH 1: HOME (DOMESTIK)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomePage(),
            ),
          ],
        ),

        // BRANCH 2: INTERNASIONAL
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/international',
              builder: (context, state) => const InternationalPage(),
            ),
          ],
        ),

        // BRANCH 3: PROFILE
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const Scaffold(
                body: Center(child: Text("Kevin Artan - AFL 3 DEPD")),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);