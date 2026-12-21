import 'package:flutter/material.dart';
import 'web_shell.dart';

/// Phone cards are drawn for a ~370 px column; this is how many fit side by side in a desktop page
/// (sidebar, page padding and the 1240 px page limit taken off). Always 1 on a phone.
int cardColumns(BuildContext context, {int max = 3}) {
  if (!isDesktopWeb(context)) return 1;
  final width = (MediaQuery.sizeOf(context).width - 248).clamp(0, 1240) - 32;
  return (width / 370).floor().clamp(1, max);
}

/// Puts the cards of a phone list in columns on desktop:
///
///     final rows = CardRows(context, items.length);
///     ListView.builder(itemCount: rows.length, itemBuilder: rows.builder((context, i) => card(items[i])))
///
/// [header] and [footer] items (counted in [count]) keep a full row. With one column the list is unchanged.
class CardRows {
  final int count;
  final int header;
  final int footer;
  final int columns;

  CardRows(BuildContext context, this.count, {this.header = 0, this.footer = 0, int max = 3, @visibleForTesting int? columns})
      : columns = columns ?? cardColumns(context, max: max);

  int get length => header + ((count - header - footer) / columns).ceil() + footer;

  IndexedWidgetBuilder builder(IndexedWidgetBuilder item) => (context, row) {
        if (columns == 1 || row < header) return item(context, row);
        if (row >= length - footer) return item(context, count - (length - row));
        final first = header + (row - header) * columns;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = first; i < first + columns; i++) ...[
              if (i > first) const SizedBox(width: 12),
              Expanded(child: i < count - footer ? item(context, i) : const SizedBox.shrink()),
            ],
          ],
        );
      };
}
