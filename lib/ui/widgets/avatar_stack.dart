import 'package:flutter/material.dart';
import '../theme.dart';

/// Avatar Stack Widget
/// Overlapping circular user avatars.
class AvatarStack extends StatelessWidget {
  final int count;
  final double size;

  const AvatarStack({super.key, required this.count, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + (count - 1) * (size * 0.6),
      height: size,
      child: Stack(
        children: List.generate(count, (index) {
          return Positioned(
            left: index * (size * 0.6),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.pureBlack, width: 2),
              ),
              child: ClipOval(
                child: Image.network(
                  'https://i.pravatar.cc/${size.toInt() * 2}?img=${index + 15}',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: [
                      AppTheme.vibrantOrange,
                      Colors.blue,
                      Colors.purple,
                    ][index % 3],
                    child: Icon(
                      Icons.person,
                      color: AppTheme.white,
                      size: size * 0.5,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
