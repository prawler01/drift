import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task_list.dart' as tl;
import '../providers/task_provider.dart';
import '../providers/auth_provider.dart';
import '../app.dart';
import '../theme/app_theme.dart';
import 'streak_badge.dart';

class SidebarDrawer extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(listsProvider);
    final tasks = ref.watch(tasksProvider);
    final activeListId = ref.watch(activeListIdProvider);
    final streak = ref.watch(streakProvider);
    final authState = ref.watch(authStateProvider);
    final themeMode = ref.watch(themeProvider);

    int getCount(int? listId) {
      if (listId == null) return tasks.where((t) => !t.completed).length;
      return tasks.where((t) => t.listId == listId && !t.completed).length;
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Logo
            Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppTheme.accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text('✓', style: TextStyle(color: AppTheme.bgPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text('Drift', style: GoogleFonts.syne(fontSize: 22, fontWeight: FontWeight.w700)),
                  Spacer(),
                  streak.when(
                    data: (s) => StreakBadge(streak: s),
                    loading: () => SizedBox.shrink(),
                    error: (_, __) => SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: Theme.of(context).dividerColor),

            // All Tasks
            _NavItem(
              icon: '📥',
              label: 'All Tasks',
              count: getCount(null),
              active: activeListId == null,
              onTap: () {
                ref.read(activeListIdProvider.notifier).state = null;
                Navigator.pop(context);
              },
            ),

            // Lists header
            Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 12, 4),
              child: Row(
                children: [
                  Text('LISTS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1, color: AppTheme.textTertiary)),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.add, size: 18, color: AppTheme.textTertiary),
                    onPressed: () => _showAddListDialog(context, ref),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(minWidth: 30, minHeight: 30),
                  ),
                ],
              ),
            ),

            // Lists
            ...lists.map((list) => _NavItem(
              icon: list.icon,
              label: list.name,
              count: getCount(list.id),
              active: activeListId == list.id,
              onTap: () {
                ref.read(activeListIdProvider.notifier).state = list.id;
                Navigator.pop(context);
              },
            )),

            Spacer(),
            Divider(height: 1, color: Theme.of(context).dividerColor),

            // Theme toggle
            ListTile(
              leading: Icon(
                themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
                size: 18,
                color: AppTheme.textSecondary,
              ),
              title: Text(
                themeMode == ThemeMode.dark ? 'Light mode' : 'Dark mode',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
              dense: true,
              onTap: () => ref.read(themeProvider.notifier).toggle(),
            ),

            // Auth
            authState.when(
              data: (user) {
                if (user != null) {
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 14,
                      backgroundImage: user.photoURL != null ? NetworkImage(user.photoURL!) : null,
                      child: user.photoURL == null ? Icon(Icons.person, size: 16) : null,
                    ),
                    title: Text(user.displayName ?? 'Signed in', style: TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                    subtitle: Text('Sign out', style: TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
                    dense: true,
                    onTap: () => ref.read(authServiceProvider).signOut(),
                  );
                }
                return Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: Text('G', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      label: Text('Sign in to sync'),
                      onPressed: () async {
                        await ref.read(authServiceProvider).signInWithGoogle();
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Theme.of(context).dividerColor),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                );
              },
              loading: () => SizedBox.shrink(),
              error: (_, __) => SizedBox.shrink(),
            ),
            SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showAddListDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('New List'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: 'List name...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(listsProvider.notifier).addList(
                  tl.TaskList(name: controller.text.trim()),
                );
                Navigator.pop(ctx);
              }
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      child: Material(
        color: active ? AppTheme.accentMuted : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Text(icon, style: TextStyle(fontSize: 15)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: active ? AppTheme.accent : AppTheme.textSecondary,
                    ),
                  ),
                ),
                if (count > 0)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: active ? AppTheme.accent.withOpacity(0.2) : AppTheme.bgTertiary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: active ? AppTheme.accent : AppTheme.textTertiary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
