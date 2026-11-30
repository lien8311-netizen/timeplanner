import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../application/google_auth_controller.dart';

Future<void> showGoogleAccountSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const GoogleAccountSheet(),
  );
}

class GoogleAccountSheet extends ConsumerWidget {
  const GoogleAccountSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(googleAuthControllerProvider);
    final controller = ref.read(googleAuthControllerProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Google Calendar', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (auth.error != null) ...[
              Text(auth.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 12),
            ],
            if (!auth.signedIn) ...[
              const Text('Sign in to overlay your Google Calendar events on the daily planner.'),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: controller.signIn,
                icon: const Icon(Icons.login),
                label: const Text('Sign in with Google'),
              ),
            ] else ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: GoogleUserCircleAvatar(identity: auth.account!),
                title: Text(auth.account!.displayName ?? auth.account!.email),
                subtitle: Text(auth.account!.email),
              ),
              const SizedBox(height: 8),
              if (!auth.authorized)
                FilledButton.icon(
                  onPressed: controller.requestCalendarAccess,
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Grant calendar access'),
                )
              else
                Row(
                  children: [
                    Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary, size: 18),
                    const SizedBox(width: 8),
                    const Text('Calendar events are syncing into the daily planner.'),
                  ],
                ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: controller.signOut,
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
