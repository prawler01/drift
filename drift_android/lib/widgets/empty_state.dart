import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class EmptyStateWidget extends StatelessWidget {
  final String type;

  const EmptyStateWidget({this.type = 'no-tasks'});

  @override
  Widget build(BuildContext context) {
    String emoji, heading, subtext;
    String? hint;

    switch (type) {
      case 'all-done':
        emoji = '🌿';
        heading = 'All caught up';
        subtext = "You're free. Enjoy it.";
        hint = null;
        break;
      default:
        emoji = '🌿';
        heading = 'Nothing here yet.';
        subtext = "What needs doing?";
        hint = 'Tap + to add a task';
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.all(48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: TextStyle(fontSize: 48)),
            SizedBox(height: 16),
            Text(
              heading,
              style: GoogleFonts.syne(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.headlineMedium?.color,
              ),
            ),
            SizedBox(height: 8),
            Text(
              subtext,
              style: TextStyle(
                fontSize: 15,
                color: AppTheme.textSecondary,
              ),
            ),
            if (hint != null) ...[
              SizedBox(height: 24),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.bgTertiary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  hint,
                  style: TextStyle(fontSize: 11, color: AppTheme.textTertiary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
