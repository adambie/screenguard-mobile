import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api_client.dart';
import '../l10n.dart';

/// A sentence a parent can act on, instead of the exception's own text.
/// Server-side messages (4xx with an `error` body) are already written for
/// people, so they pass through; everything else is classified.
String friendlyError(AppLocalizations l, Object e) {
  if (e is ApiException) {
    return e.statusCode >= 500 ? l.errServer : e.message;
  }
  if (e is TimeoutException) return l.errTimeout;
  if (e is SocketException || e is http.ClientException || e is HandshakeException) {
    return l.errOffline;
  }
  return l.errUnexpected;
}

/// The friendly message, with the technical text one tap away under Details.
class ErrorView extends StatefulWidget {
  final Object error;
  final VoidCallback? onRetry;
  final bool center;
  const ErrorView({super.key, required this.error, this.onRetry, this.center = false});

  @override
  State<ErrorView> createState() => _ErrorViewState();
}

class _ErrorViewState extends State<ErrorView> {
  bool _details = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final align = widget.center ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        Text(friendlyError(l, widget.error),
            textAlign: widget.center ? TextAlign.center : TextAlign.start,
            style: TextStyle(color: cs.onSurfaceVariant)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (widget.onRetry != null)
              FilledButton(onPressed: widget.onRetry, child: Text(l.retry)),
            TextButton(
              onPressed: () => setState(() => _details = !_details),
              child: Text(_details ? l.hideDetails : l.details),
            ),
          ],
        ),
        if (_details)
          SelectableText(widget.error.toString(),
              style: TextStyle(
                  fontFamily: 'monospace', fontSize: 12, color: cs.onSurfaceVariant)),
      ],
    );
  }
}
