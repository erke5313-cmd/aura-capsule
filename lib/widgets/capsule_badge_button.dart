import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/capsule_provider.dart';

class CapsuleBadgeButton extends StatelessWidget {
  const CapsuleBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final totalPieces = context.watch<CapsuleProvider>().totalPiecesCount;

    return IconButton(
      tooltip: 'My Capsule',
      onPressed: () => context.push('/capsule'),
      icon: Badge.count(
        count: totalPieces,
        isLabelVisible: totalPieces > 0,
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}
