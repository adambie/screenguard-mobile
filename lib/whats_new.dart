import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';

/// Names the news below. Change it (and the texts) only when a release has
/// something to tell; other updates show nothing.
const whatsNewId = '0.0.21';
const _key = 'whats_new';

/// Called from `main()`, before anyone can sign in: a fresh install has nothing
/// "new" to be told, so it starts as already seen.
Future<void> initWhatsNew() async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getString(_key) == null && prefs.getString('server_url') == null) {
    await prefs.setString(_key, whatsNewId);
  }
}

/// Once after an update. Returns when the parent has closed it.
Future<void> showWhatsNew(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getString(_key) == whatsNewId || !context.mounted) return;
  final l = AppLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.whatsNewTitle),
      content: SingleChildScrollView(child: Text(l.whatsNewText)),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    ),
  );
  await prefs.setString(_key, whatsNewId);
}
