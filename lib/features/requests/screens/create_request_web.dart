import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/web/web_card.dart';

const _orange = Color(0xFFFF7A00);
const _green = Color(0xFF059669);

/// Desktop frame shared by the three steps of a new request: the steps on top, the content in the
/// middle, and the two buttons always in the same place at the bottom.
class RequestStepWeb extends StatelessWidget {
  final int step;
  final String title;
  final String subtitle;
  final List<Widget> main;
  final List<Widget> side;
  final String backLabel;
  final VoidCallback onBack;
  final String nextLabel;
  final VoidCallback onNext;

  /// False greys the button; it stays clickable, so the page can say what is missing.
  final bool ready;
  final bool busy;
  final String? note;

  const RequestStepWeb({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.main,
    required this.side,
    required this.backLabel,
    required this.onBack,
    required this.nextLabel,
    required this.onNext,
    this.ready = true,
    this.busy = false,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final ar = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(6));
    return Column(
      children: [
        Expanded(
          child: WebPage(
            title: title,
            top: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(subtitle, style: webText(13, webMuted)),
                const SizedBox(height: 16),
                _steps(ar),
              ],
            ),
            main: main,
            side: side,
          ),
        ),
        Material(
          color: Colors.white,
          shape: const Border(top: BorderSide(color: webLine)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 140,
                  height: 46,
                  child: OutlinedButton(
                    onPressed: onBack,
                    style: OutlinedButton.styleFrom(shape: shape, side: const BorderSide(color: webLine)),
                    child: Text(backLabel, style: webText(13.5, webMuted, FontWeight.w700)),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      note ?? (ar ? 'الخطوة $step من 3' : 'Step $step of 3'),
                      textAlign: TextAlign.center,
                      style: webText(12, webMuted),
                    ),
                  ),
                ),
                SizedBox(
                  width: 260,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: busy ? null : onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ready ? _orange : const Color(0xFFCBD5E1),
                      disabledBackgroundColor: const Color(0xFFCBD5E1),
                      elevation: 0,
                      shape: shape,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(nextLabel, style: webText(14, Colors.white, FontWeight.w700)),
                        const SizedBox(width: 8),
                        busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _steps(bool ar) {
    final labels = ar
        ? const ['صورة القطعة', 'التفاصيل والسيارة', 'التأكيد والنشر']
        : const ['Part photo', 'Part and car details', 'Review and send'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: webBox(radius: 6),
      child: Row(
        children: [
          for (var i = 1; i <= 3; i++) ...[
            if (i > 1)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: i <= step ? _green : webLine,
                ),
              ),
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i < step ? _green : (i == step ? _orange : webSoft),
                shape: BoxShape.circle,
              ),
              child: i < step
                  ? const Icon(Icons.check_rounded, size: 17, color: Colors.white)
                  : Text('$i', style: webText(12.5, i == step ? Colors.white : webMuted, FontWeight.w800, 1.2)),
            ),
            const SizedBox(width: 10),
            Text(
              labels[i - 1],
              style: webText(13.5, i == step ? webInk : webMuted, i == step ? FontWeight.w800 : FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}

/// Two columns when there is room, one under the other when there is not.
class RequestColumns extends StatelessWidget {
  final List<Widget> first;
  final List<Widget> second;
  const RequestColumns({super.key, required this.first, required this.second});

  Widget _column(List<Widget> items) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 16, children: items);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, box) => box.maxWidth >= 820
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [Expanded(child: _column(first)), Expanded(child: _column(second))],
              )
            : _column([...first, ...second]),
      );
}
