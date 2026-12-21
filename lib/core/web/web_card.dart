import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// The look shared by the desktop pages.

const webInk = Color(0xFF0F172A);
const webMuted = Color(0xFF64748B);
const webLine = Color(0xFFE2E8F0);
const webSoft = Color(0xFFF1F5F9);

BoxDecoration webBox({Color border = webLine, double radius = 12}) => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    );

TextStyle webText(double size, Color color, [FontWeight weight = FontWeight.w600, double height = 1.4]) =>
    GoogleFonts.cairo(fontSize: size, color: color, fontWeight: weight, height: height);

/// White card that lifts under the mouse. Its content is clipped inside the border, so photo corners stay clean.
/// Without [child] it is the grey box shown while loading.
class WebCard extends StatefulWidget {
  final Widget? child;
  final VoidCallback? onTap;
  const WebCard({super.key, this.child, this.onTap});

  @override
  State<WebCard> createState() => _WebCardState();
}

class _WebCardState extends State<WebCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: webBox(border: _hover ? const Color(0xFFFDBA74) : webLine).copyWith(
          boxShadow: [BoxShadow(color: Color(_hover ? 0x1A0F172A : 0x000F172A), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Material(
            color: widget.child == null ? webSoft : Colors.white,
            child: widget.child == null
                ? null
                : InkWell(hoverColor: Colors.transparent, onTap: widget.onTap, onHover: (v) => setState(() => _hover = v), child: widget.child),
          ),
        ),
      );
}

List<Widget> _spaced(List<Widget> items) => [
      for (var i = 0; i < items.length; i++) ...[if (i > 0) const SizedBox(height: 16), items[i]],
    ];

/// Desktop page: a title, a [main] column and a narrower [side] column.
class WebPage extends StatelessWidget {
  final String title;
  final List<Widget> main;
  final List<Widget> side;
  final bool sideFirst;
  final Widget? leading;

  /// Full-width row between the title and the columns.
  final Widget? top;
  const WebPage({super.key, required this.title, required this.main, required this.side, this.sideFirst = false, this.leading, this.top});

  @override
  Widget build(BuildContext context) {
    // Below ~1100 px the sidebar leaves no room for two columns.
    final wide = MediaQuery.sizeOf(context).width >= 1100;
    final columns = [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _spaced(main))),
      const SizedBox(width: 16),
      SizedBox(width: 340, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _spaced(side))),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(child: Text(title, style: webText(22, webInk, FontWeight.w800))),
            ]),
            if (top != null) top!,
            const SizedBox(height: 16),
            if (wide)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: sideFirst ? columns.reversed.toList() : columns)
            else
              ..._spaced(sideFirst ? [...side, ...main] : [...main, ...side]),
          ],
        ),
      ),
    );
  }
}

/// White box with a title.
class WebSection extends StatelessWidget {
  final String? title;
  final Widget child;
  const WebSection({super.key, this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: webBox(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(title!, style: webText(16, webInk, FontWeight.w800)),
              const SizedBox(height: 16),
            ],
            child,
          ],
        ),
      );
}

/// Clickable row: icon, title, one line under it.
class WebLinkCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const WebLinkCard(this.icon, this.title, this.subtitle, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 76,
        child: WebCard(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 21, color: const Color(0xFFFF7A00)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: webText(14, webInk, FontWeight.w800)),
                    Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: webText(12, webMuted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFF94A3B8)),
            ]),
          ),
        ),
      );
}
