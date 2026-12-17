import 'package:auto_route/auto_route.dart';
import 'package:client_feed/client_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The Feed tab, open to guests (BRQ-01 R18, AC21): the relevance feed of
/// upcoming Public Events (Story 103.3).
@RoutePage()
class FeedTabScreen extends StatelessWidget {
  const FeedTabScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const MainTabTickerMode(child: FeedView());
}
