import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/models.dart';
import '../services/store.dart';
import '../prabencana_routes.dart';

class PrabencanaPage extends StatelessWidget {
  final List<Widget> children;
  final bool showBottomNav;
  final Widget? footer;
  final bool scrollable;

  const PrabencanaPage({
    super.key,
    required this.children,
    this.showBottomNav = false,
    this.footer,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);
    return Theme(
      data: baseTheme.copyWith(
        scaffoldBackgroundColor: prabencanaBg,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme),
        primaryTextTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.primaryTextTheme),
        colorScheme: baseTheme.colorScheme.copyWith(primary: prabencanaNavy),
      ),
      child: Scaffold(
        backgroundColor: prabencanaBg,
        body: SafeArea(
          child: scrollable
              ? SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                )
              : Column(children: children),
        ),
        bottomNavigationBar: showBottomNav ? const PrabencanaBottomNav() : null,
        bottomSheet: footer,
      ),
    );
  }
}

class PrabencanaTopBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? right;
  final VoidCallback? onBack;

  const PrabencanaTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.right,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) => Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: prabencanaLine)),
        ),
        child: Row(
          children: <Widget>[
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onBack ?? () => Get.back<void>(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: prabencanaBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.arrow_back_rounded, color: prabencanaNavy, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: prabencanaInk)),
                  if (subtitle != null)
                    Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: prabencanaMuted)),
                ],
              ),
            ),
            if (right != null) right!,
          ],
        ),
      );
}

class PrabencanaNavyHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? badge;
  final String? meta;

  const PrabencanaNavyHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.badge,
    this.meta,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: prabencanaNavy,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const <BoxShadow>[
              BoxShadow(color: Color(0x26002147), blurRadius: 24, offset: Offset(0, 8)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  if (badge != null) badge!,
                  const Spacer(),
                  if (meta != null)
                    Flexible(child: Text(meta!, textAlign: TextAlign.end, style: const TextStyle(color: Colors.white70, fontSize: 10))),
                ],
              ),
              const SizedBox(height: 14),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 23, height: 1.2, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
            ],
          ),
        ),
      );
}

class PrabencanaSection extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget? action;
  final Widget child;

  const PrabencanaSection({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, color: prabencanaOrange, size: 18),
                  const SizedBox(width: 7),
                ],
                Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: prabencanaInk))),
                if (action != null) action!,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );
}

class PrabencanaCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;

  const PrabencanaCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: double.infinity,
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: prabencanaLine),
              boxShadow: const <BoxShadow>[
                BoxShadow(color: Color(0x0C172B4D), blurRadius: 8, offset: Offset(0, 2)),
              ],
            ),
            child: child,
          ),
        ),
      );
}

class PrabencanaButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool navy;
  final bool outline;
  final bool compact;

  const PrabencanaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.navy = false,
    this.outline = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = outline ? prabencanaNavy : Colors.white;
    final background = outline ? Colors.white : (navy ? prabencanaNavy : prabencanaOrange);
    return SizedBox(
      width: double.infinity,
      height: compact ? 42 : 48,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 17),
        label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          backgroundColor: background,
          side: BorderSide(color: outline ? prabencanaLine : background),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          disabledForegroundColor: const Color(0xFFA0AEC0),
          disabledBackgroundColor: const Color(0xFFE5EAF1),
        ),
      ),
    );
  }
}

class PrabencanaBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const PrabencanaBadge({
    super.key,
    required this.label,
    this.background = const Color(0xFFF0F4F9),
    this.foreground = prabencanaNavy,
  });

  factory PrabencanaBadge.program(String program) => PrabencanaBadge(
        label: program,
        background: PrabencanaProgram.color(program),
        foreground: PrabencanaProgram.foreground(program),
      );

  factory PrabencanaBadge.level(String level) {
    Color bg;
    Color fg;
    switch (level.toUpperCase()) {
      case 'TANGGUH':
        bg = const Color(0xFFD6F0DF);
        fg = const Color(0xFF176B3A);
        break;
      case 'TANGKAS':
        bg = const Color(0xFFFFE0BD);
        fg = const Color(0xFFA24E00);
        break;
      default:
        bg = const Color(0xFFFFF4CC);
        fg = const Color(0xFF8A6500);
    }
    return PrabencanaBadge(label: level.toUpperCase(), background: bg, foreground: fg);
  }

  factory PrabencanaBadge.status(String status) {
    Color bg;
    Color fg;
    switch (status) {
      case PrabencanaStatus.scheduled:
        bg = const Color(0xFFE8EEF7);
        fg = prabencanaNavy;
        break;
      case PrabencanaStatus.ongoing:
        bg = const Color(0xFFFFF1DE);
        fg = const Color(0xFFB35F00);
        break;
      case PrabencanaStatus.completed:
        bg = const Color(0xFFE4F4EA);
        fg = prabencanaGreen;
        break;
      default:
        bg = const Color(0xFFFDECEC);
        fg = prabencanaRed;
    }
    return PrabencanaBadge(label: status, background: bg, foreground: fg);
  }

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(30)),
        child: Text(label, style: TextStyle(color: foreground, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .2)),
      );
}

class PrabencanaEmpty extends StatelessWidget {
  final String text;
  final String? subtitle;
  const PrabencanaEmpty({super.key, required this.text, this.subtitle});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFD5DCE8), style: BorderStyle.solid),
        ),
        child: Column(
          children: <Widget>[
            const Icon(Icons.inbox_outlined, color: Color(0xFFA0AEC0), size: 30),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: prabencanaInk, fontSize: 12, fontWeight: FontWeight.w700)),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(subtitle!, textAlign: TextAlign.center, style: const TextStyle(color: prabencanaMuted, fontSize: 10)),
            ],
          ],
        ),
      );
}

class PrabencanaInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const PrabencanaInfoRow({super.key, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: prabencanaBg, borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, size: 18, color: prabencanaNavy),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text(label, style: const TextStyle(color: prabencanaMuted, fontSize: 10)),
                const SizedBox(height: 3),
                Text(value, style: const TextStyle(color: prabencanaInk, fontSize: 12, fontWeight: FontWeight.w700, height: 1.4)),
              ]),
            ),
          ],
        ),
      );
}

class PrabencanaSelect extends StatelessWidget {
  final String? value;
  final String hint;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const PrabencanaSelect({
    super.key,
    required this.value,
    required this.hint,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: prabencanaLine)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: prabencanaLine)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: prabencanaOrange)),
        ),
        hint: Text(hint, style: const TextStyle(color: Color(0xFFA0AEC0), fontSize: 12)),
        items: options.map((String item) => DropdownMenuItem<String>(value: item, child: Text(item, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)))).toList(),
        onChanged: onChanged,
      );
}

class PrabencanaBottomNav extends StatelessWidget {
  const PrabencanaBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final current = Get.currentRoute;
    final selected = current == PrabencanaRoutes.portal
        ? 1
        : current == PrabencanaRoutes.account
            ? 2
            : 0;
    const routes = <String>[
      PrabencanaRoutes.dashboard,
      PrabencanaRoutes.portal,
      PrabencanaRoutes.account,
    ];
    const labels = <String>['Beranda', 'Data', 'Akun'];
    const icons = <IconData>[
      Icons.grid_view_rounded,
      Icons.apartment_rounded,
      Icons.person_outline_rounded,
    ];
    return SafeArea(
      top: false,
      child: Container(
        height: 66,
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: prabencanaLine))),
        child: Row(
          children: List<Widget>.generate(3, (int i) {
            final active = i == selected;
            return Expanded(
              child: InkWell(
                onTap: () => Get.offNamed<void>(routes[i]),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 28,
                      decoration: BoxDecoration(color: active ? const Color(0xFFFFE9CC) : Colors.transparent, borderRadius: BorderRadius.circular(20)),
                      child: Icon(icons[i], size: 19, color: active ? prabencanaOrange : prabencanaMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(labels[i], style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: active ? prabencanaNavy : prabencanaMuted)),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class PrabencanaActivityTile extends StatelessWidget {
  final PrabencanaActivity activity;
  final bool showProgram;
  const PrabencanaActivityTile({super.key, required this.activity, this.showProgram = true});

  @override
  Widget build(BuildContext context) => PrabencanaCard(
        onTap: () => Get.toNamed<void>(PrabencanaRoutes.activity, arguments: <String, dynamic>{'id': activity.id}),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(children: <Widget>[
              if (showProgram) PrabencanaBadge.program(activity.program),
              if (showProgram) const SizedBox(width: 7),
              Expanded(child: Text('${PrabencanaStore.formatDate(activity.date)}${activity.time == null ? '' : ' • ${activity.time} WIB'}', style: const TextStyle(color: prabencanaMuted, fontSize: 10))),
              PrabencanaBadge.status(activity.status),
            ]),
            const SizedBox(height: 9),
            Text(activity.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: prabencanaInk)),
            const SizedBox(height: 3),
            Text(activity.location, style: const TextStyle(fontSize: 10, color: prabencanaMuted)),
          ],
        ),
      );
}

void prabencanaMessage(String message, {bool error = false}) {
  Get.snackbar(
    error ? 'Perlu diperiksa' : 'Informasi',
    message,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(14),
    borderRadius: 12,
    backgroundColor: error ? prabencanaRed : prabencanaNavy,
    colorText: Colors.white,
    duration: const Duration(seconds: 3),
  );
}

String prabencanaDateIso(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
