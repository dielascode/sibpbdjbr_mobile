import 'package:flutter/material.dart';
import 'package:cross_file/cross_file.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../models/trc_models.dart';
import '../services/trc_store.dart';

import 'dart:typed_data';

TextStyle trcText({
  double size = 13,
  FontWeight weight = FontWeight.w500,
  Color color = TrcPalette.ink,
  double? height,
}) => GoogleFonts.plusJakartaSans(
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
);

ThemeData trcTheme(BuildContext context) => Theme.of(context).copyWith(
  scaffoldBackgroundColor: Colors.white,
  textTheme: GoogleFonts.plusJakartaSansTextTheme(Theme.of(context).textTheme),
  colorScheme: Theme.of(context).colorScheme
      .copyWith(primary: TrcPalette.navy, secondary: TrcPalette.brand),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: TrcPalette.navy,
    elevation: 0,
  ),
);

class TrcStatusPill extends StatelessWidget {
  const TrcStatusPill({super.key, required this.label, this.tone = 'gray'});
  final String label;
  final String tone;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (tone) {
      case 'orange':
        bg = const Color(0xFFFFF1E4);
        fg = const Color(0xFFB85C00);
        break;
      case 'green':
        bg = const Color(0xFFE9F8F1);
        fg = const Color(0xFF087A51);
        break;
      case 'red':
        bg = const Color(0xFFFFEEEE);
        fg = const Color(0xFFBC2F2F);
        break;
      case 'blue':
        bg = const Color(0xFFEAF4FF);
        fg = const Color(0xFF1763A5);
        break;
      case 'amber':
        bg = const Color(0xFFFFF7E5);
        fg = const Color(0xFF946200);
        break;
      case 'navy':
        bg = TrcPalette.navy;
        fg = Colors.white;
        break;
      default:
        bg = const Color(0xFFF0F2F5);
        fg = const Color(0xFF667085);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: fg.withOpacity(.12)),
      ),
      child: Text(
        label,
        style: trcText(size: 10, weight: FontWeight.w800, color: fg),
      ),
    );
  }
}

String trcPriorityTone(String priority) => priority == 'Tinggi'
    ? 'red'
    : priority == 'Sedang'
    ? 'amber'
    : 'gray';
String trcNeedTone(String status) {
  switch (status) {
    case TrcNeedStatus.identified:
      return 'gray';
    case TrcNeedStatus.submitted:
      return 'blue';
    case TrcNeedStatus.waitingApproval:
      return 'amber';
    case TrcNeedStatus.approved:
      return 'green';
    case TrcNeedStatus.prepared:
      return 'blue';
    case TrcNeedStatus.distributed:
      return 'orange';
    case TrcNeedStatus.received:
      return 'green';
    default:
      return 'gray';
  }
}

String trcSyncTone(String status) {
  switch (status) {
    case 'Menunggu Sinkronisasi':
      return 'amber';
    case 'Sedang Mengirim':
      return 'blue';
    case 'Berhasil Tersinkronisasi':
      return 'green';
    case 'Gagal Mengirim':
      return 'red';
    default:
      return 'gray';
  }
}

IconData trcTypeIcon(String type) {
  switch (type.toLowerCase()) {
    case 'banjir':
      return Icons.waves_rounded;
    case 'tanah longsor':
      return Icons.landscape_outlined;
    case 'angin kencang':
      return Icons.air_rounded;
    case 'kebakaran':
      return Icons.local_fire_department_outlined;
    case 'pohon tumbang':
      return Icons.park_outlined;
    default:
      return Icons.warning_amber_rounded;
  }
}

class TrcLogo extends StatelessWidget {
  const TrcLogo({super.key, this.size = 44});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: TrcPalette.navy,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Container(
          width: size * .79,
          height: size * .79,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: CustomPaint(painter: _TrcLogoPainter()),
        ),
      ),
    ),
  );
}

class _TrcLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Path outer = Path()
      ..moveTo(size.width * .5, size.height * .12)
      ..lineTo(size.width * .87, size.height * .78)
      ..lineTo(size.width * .13, size.height * .78)
      ..close();
    canvas.drawPath(
      outer,
      Paint()
        ..color = TrcPalette.brand
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      outer,
      Paint()
        ..color = TrcPalette.navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .07
        ..strokeJoin = StrokeJoin.round,
    );
    final Path inner = Path()
      ..moveTo(size.width * .5, size.height * .34)
      ..lineTo(size.width * .68, size.height * .68)
      ..lineTo(size.width * .32, size.height * .68)
      ..close();
    canvas.drawPath(inner, Paint()..color = TrcPalette.navy);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TrcButton extends StatelessWidget {
  const TrcButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = TrcButtonVariant.navy,
    this.enabled = true,
    this.expand = true,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final TrcButtonVariant variant;
  final bool enabled;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    Color background = TrcPalette.navy;
    Color foreground = Colors.white;
    BorderSide side = BorderSide.none;
    switch (variant) {
      case TrcButtonVariant.orange:
        background = TrcPalette.brand;
        break;
      case TrcButtonVariant.ghost:
        background = Colors.white;
        foreground = TrcPalette.navy;
        side = const BorderSide(color: TrcPalette.line);
        break;
      case TrcButtonVariant.soft:
        background = const Color(0xFFFFF1E4);
        foreground = TrcPalette.brand;
        break;
      case TrcButtonVariant.danger:
        background = const Color(0xFFDC2626);
        break;
      case TrcButtonVariant.navy:
        break;
    }
    final Widget child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, size: 18),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: trcText(
              size: 13,
              weight: FontWeight.w800,
              color: foreground,
            ),
          ),
        ),
      ],
    );
    return SizedBox(
      width: expand ? double.infinity : null,
      child: OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          side: side,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          disabledBackgroundColor: background.withOpacity(.5),
        ),
        child: child,
      ),
    );
  }
}

enum TrcButtonVariant { navy, orange, ghost, soft, danger }

class TrcCard extends StatelessWidget {
  const TrcCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(15),
    this.onTap,
    this.margin,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TrcPalette.line),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class TrcSectionTitle extends StatelessWidget {
  const TrcSectionTitle(this.title, {super.key, this.trailing, this.top = 20});
  final String title;
  final Widget? trailing;
  final double top;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 9),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: trcText(
              size: 15,
              weight: FontWeight.w800,
              color: TrcPalette.navy,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class TrcKeyValue extends StatelessWidget {
  const TrcKeyValue({
    super.key,
    required this.label,
    this.value,
    this.valueColor,
  });
  final String label;
  final String? value;
  final Color? valueColor;
  @override
  Widget build(BuildContext context) {
    final bool unknown = value == null || value!.isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: trcText(size: 12, color: TrcPalette.muted),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              unknown ? 'Belum diketahui' : value!,
              textAlign: TextAlign.right,
              style: trcText(
                size: 12,
                weight: FontWeight.w700,
                color: unknown
                    ? const Color(0xFFB7791F)
                    : (valueColor ?? TrcPalette.navy),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TrcInfoRow extends StatelessWidget {
  const TrcInfoRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.onTap,
    this.trailing,
  });
  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3FB),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: TrcPalette.navy, size: 20),
              ),
              const SizedBox(width: 11),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: trcText(
                      size: 13,
                      weight: FontWeight.w800,
                      color: TrcPalette.navy,
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: trcText(
                        size: 11.5,
                        color: TrcPalette.muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
            if (onTap != null)
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA4B2)),
          ],
        ),
      ),
    ),
  );
}

class TrcNotice extends StatelessWidget {
  const TrcNotice({super.key, required this.child, this.tone = 'orange'});
  final Widget child;
  final String tone;
  @override
  Widget build(BuildContext context) {
    Color bg = const Color(0xFFFFF1E4), fg = const Color(0xFF9A4D00);
    if (tone == 'green') {
      bg = const Color(0xFFEAF8F1);
      fg = const Color(0xFF087A51);
    }
    if (tone == 'amber') {
      bg = const Color(0xFFFFF7E5);
      fg = const Color(0xFF946200);
    }
    if (tone == 'navy') {
      bg = TrcPalette.navy;
      fg = Colors.white;
    }
    if (tone == 'orangeSolid') {
      bg = TrcPalette.brand;
      fg = Colors.white;
    }
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info_outline_rounded, size: 18, color: fg),
          const SizedBox(width: 9),
          Expanded(
            child: DefaultTextStyle(
              style: trcText(size: 11.5, color: fg, height: 1.45),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class TrcPage extends StatelessWidget {
  const TrcPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.onBack,
    this.trailing,
    this.footer,
    this.bottomNavigation = false,
    this.showConnection = true,
  });
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Widget? footer;
  final bool bottomNavigation;
  final bool showConnection;

  @override
  Widget build(BuildContext context) => Theme(
    data: trcTheme(context),
    child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            if (showConnection) const TrcConnectionBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 7, 16, 10),
              child: Row(
                children: <Widget>[
                  if (onBack != null) ...<Widget>[
                    InkWell(
                      onTap: onBack,
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: TrcPalette.soft,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: TrcPalette.line),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: TrcPalette.navy,
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: trcText(
                            size: 18,
                            weight: FontWeight.w800,
                            color: TrcPalette.navy,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: trcText(size: 11, color: TrcPalette.muted),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            if (footer != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 11, 16, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: TrcPalette.line)),
                ),
                child: footer!,
              ),
            if (bottomNavigation) const TrcBottomNavigation(),
          ],
        ),
      ),
    ),
  );
}

class TrcConnectionBar extends StatelessWidget {
  const TrcConnectionBar({super.key});
  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    return Obx(() {
      final bool online = store.online.value;
      final int pending = store.pendingCount;
      final Color bg = !online
          ? const Color(0xFFFFF5DF)
          : pending > 0
          ? const Color(0xFFEAF4FF)
          : const Color(0xFFEAF8F1);
      final Color fg = !online
          ? const Color(0xFF946200)
          : pending > 0
          ? const Color(0xFF1763A5)
          : const Color(0xFF087A51);
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
        child: InkWell(
          onTap: () => showTrcOutboxSheet(context),
          borderRadius: BorderRadius.circular(30),
          child: Container(
            height: 31,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                  size: 14,
                  color: fg,
                ),
                const SizedBox(width: 6),
                Text(
                  !online
                      ? 'Offline${pending > 0 ? ' • $pending menunggu sinkronisasi' : ''}'
                      : pending > 0
                      ? 'Online • $pending dalam proses'
                      : 'Online • Mode prototipe',
                  style: trcText(
                    size: 10.5,
                    weight: FontWeight.w800,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class TrcBottomNavigation extends StatelessWidget {
  const TrcBottomNavigation({super.key});
  @override
  Widget build(BuildContext context) {
    final String current = Get.currentRoute;
    final List<(String, String, IconData)> tabs = <(String, String, IconData)>[
      (TrcRoutes.dashboard, 'Dashboard', Icons.grid_view_rounded),
      (TrcRoutes.history, 'Riwayat', Icons.history_rounded),
      (TrcRoutes.account, 'Akun', Icons.person_outline_rounded),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: TrcPalette.line)),
      ),
      padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
      child: Row(
        children: tabs.map((e) {
          final bool active = current == e.$1;
          return Expanded(
            child: InkWell(
              onTap: () => Get.offAllNamed<void>(e.$1),
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 54,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      e.$3,
                      size: 21,
                      color: active ? TrcPalette.navy : const Color(0xFF98A2B3),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      e.$2,
                      style: trcText(
                        size: 10.5,
                        weight: FontWeight.w700,
                        color: active
                            ? TrcPalette.navy
                            : const Color(0xFF98A2B3),
                      ),
                    ),
                    if (active)
                      Container(
                        width: 22,
                        height: 2.5,
                        margin: const EdgeInsets.only(top: 3),
                        decoration: BoxDecoration(
                          color: TrcPalette.brand,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class TrcMapPreview extends StatelessWidget {
  const TrcMapPreview({
    super.key,
    required this.available,
    this.height = 150,
    this.showTeam = false,
    this.label,
  });
  final bool available;
  final double height;
  final bool showTeam;
  final String? label;
  @override
  Widget build(BuildContext context) {
    if (!available) {
      return Container(
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7E5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF2D38B)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.location_off_outlined,
              size: 26,
              color: Color(0xFF946200),
            ),
            const SizedBox(height: 7),
            Text(
              'Lokasi belum terverifikasi. Koordinat belum tersedia.',
              textAlign: TextAlign.center,
              style: trcText(
                size: 12,
                weight: FontWeight.w700,
                color: const Color(0xFF946200),
              ),
            ),
          ],
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(painter: _TrcMapPainter(showTeam: showTeam)),
            ),
            Positioned(
              left: 9,
              top: 9,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.95),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label ?? 'Pratinjau peta (ilustrasi)',
                  style: trcText(
                    size: 9.5,
                    weight: FontWeight.w800,
                    color: TrcPalette.navy,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrcMapPainter extends CustomPainter {
  _TrcMapPainter({required this.showTeam});
  final bool showTeam;
  @override
  void paint(Canvas canvas, Size size) {
    final Paint base = Paint()..color = const Color(0xFFE6EFDF);
    canvas.drawRect(Offset.zero & size, base);
    final Paint water = Paint()
      ..color = const Color(0xFF9CC9EE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    final Path river = Path()
      ..moveTo(0, size.height * .75)
      ..cubicTo(
        size.width * .18,
        size.height * .55,
        size.width * .29,
        size.height * .8,
        size.width * .48,
        size.height * .62,
      )
      ..cubicTo(
        size.width * .68,
        size.height * .4,
        size.width * .77,
        size.height * .2,
        size.width,
        size.height * .37,
      );
    canvas.drawPath(river, water);
    final Paint road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(0, size.height * .25),
      Offset(size.width, size.height * .76),
      road,
    );
    canvas.drawLine(
      Offset(size.width * .35, 0),
      Offset(size.width * .52, size.height),
      road,
    );
    canvas.drawLine(
      Offset(size.width * .7, 0),
      Offset(size.width * .78, size.height),
      road,
    );
    final Paint secondaryRoad = Paint()
      ..color = const Color(0xFFF7E3A8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(0, size.height * .53),
      Offset(size.width, size.height * .18),
      secondaryRoad,
    );
    final Paint green = Paint()..color = const Color(0xFFD3E4C6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .06,
          size.height * .62,
          size.width * .13,
          size.height * .2,
        ),
        const Radius.circular(4),
      ),
      green,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .78,
          size.height * .57,
          size.width * .16,
          size.height * .27,
        ),
        const Radius.circular(4),
      ),
      green,
    );
    final Offset pin = Offset(size.width * .59, size.height * .4);
    canvas.drawCircle(
      pin,
      15,
      Paint()..color = TrcPalette.brand.withOpacity(.22),
    );
    final Path pinPath = Path()
      ..moveTo(pin.dx, pin.dy + 19)
      ..cubicTo(
        pin.dx - 5,
        pin.dy + 10,
        pin.dx - 14,
        pin.dy + 1,
        pin.dx - 14,
        pin.dy - 8,
      )
      ..arcToPoint(
        Offset(pin.dx + 14, pin.dy - 8),
        radius: const Radius.circular(14),
        clockwise: false,
      )
      ..cubicTo(
        pin.dx + 14,
        pin.dy + 1,
        pin.dx + 5,
        pin.dy + 10,
        pin.dx,
        pin.dy + 19,
      );
    canvas.drawPath(pinPath, Paint()..color = TrcPalette.brand);
    canvas.drawCircle(
      Offset(pin.dx, pin.dy - 8),
      4,
      Paint()..color = Colors.white,
    );
    if (showTeam) {
      final Offset team = Offset(size.width * .25, size.height * .72);
      canvas.drawCircle(
        team,
        13,
        Paint()..color = const Color(0xFF2F80ED).withOpacity(.2),
      );
      canvas.drawCircle(
        team,
        5,
        Paint()
          ..color = const Color(0xFF2F80ED)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        team,
        5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrcMapPainter oldDelegate) =>
      oldDelegate.showTeam != showTeam;
}

class TrcFormField extends StatelessWidget {
  const TrcFormField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.readOnly = false,
    this.suffixIcon,
    this.onTap,
  });
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool readOnly;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: trcText(
            size: 12,
            weight: FontWeight.w800,
            color: TrcPalette.navy,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          keyboardType: keyboardType,
          maxLines: maxLines,
          minLines: maxLines == 1 ? 1 : maxLines,
          style: trcText(size: 13, color: TrcPalette.navy),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: trcText(size: 12, color: const Color(0xFF9AA4B2)),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: TrcPalette.soft,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: TrcPalette.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: TrcPalette.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: TrcPalette.brand, width: 1.5),
            ),
          ),
        ),
      ],
    ),
  );
}

class TrcSelectField extends StatelessWidget {
  const TrcSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: trcText(
            size: 12,
            weight: FontWeight.w800,
            color: TrcPalette.navy,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: options.contains(value) ? value : options.first,
          items: options
              .map(
                (String item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(item, style: trcText(size: 12.5)),
                ),
              )
              .toList(),
          onChanged: (String? next) {
            if (next != null) onChanged(next);
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: TrcPalette.soft,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 4,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: TrcPalette.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: TrcPalette.line),
            ),
          ),
        ),
      ],
    ),
  );
}

class TrcChoiceChips extends StatelessWidget {
  const TrcChoiceChips({
    super.key,
    this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.multi = false,
  });
  final String? label;
  final List<String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final bool multi;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text(
            label!,
            style: trcText(
              size: 12,
              weight: FontWeight.w800,
              color: TrcPalette.navy,
            ),
          ),
          const SizedBox(height: 7),
        ],
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: options.map((String option) {
            final bool active = selected.contains(option);
            return ChoiceChip(
              label: Text(
                option,
                style: trcText(
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: active ? Colors.white : TrcPalette.navy,
                ),
              ),
              selected: active,
              onSelected: (_) {
                if (multi) {
                  final List<String> next = List<String>.from(selected);
                  active ? next.remove(option) : next.add(option);
                  onChanged(next);
                } else {
                  onChanged(<String>[option]);
                }
              },
              selectedColor: TrcPalette.navy,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: active ? TrcPalette.navy : TrcPalette.line,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            );
          }).toList(),
        ),
      ],
    ),
  );
}

class TrcFormSection extends StatelessWidget {
  const TrcFormSection({
    super.key,
    required this.number,
    required this.title,
    required this.children,
  });
  final int number;
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      border: Border.all(color: TrcPalette.line),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: TrcPalette.navy,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$number',
                style: trcText(
                  size: 10,
                  weight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: trcText(
                  size: 13,
                  weight: FontWeight.w800,
                  color: TrcPalette.navy,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
}

class TrcSegmented extends StatelessWidget {
  const TrcSegmented({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final String value;
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: TrcPalette.soft,
      borderRadius: BorderRadius.circular(11),
    ),
    child: Row(
      children: options
          .map(
            (option) => Expanded(
              child: InkWell(
                onTap: () => onChanged(option.$1),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: value == option.$1
                        ? TrcPalette.navy
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    option.$2,
                    textAlign: TextAlign.center,
                    style: trcText(
                      size: 10.5,
                      weight: FontWeight.w800,
                      color: value == option.$1
                          ? Colors.white
                          : TrcPalette.muted,
                    ),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    ),
  );
}

class TrcPhotoPicker extends StatefulWidget {
  const TrcPhotoPicker({
    super.key,
    required this.photos,
    required this.onChanged,
    this.gpsText,
  });
  final List<Map<String, dynamic>> photos;
  final ValueChanged<List<Map<String, dynamic>>> onChanged;
  final String? gpsText;
  @override
  State<TrcPhotoPicker> createState() => _TrcPhotoPickerState();
}

class _TrcPhotoPickerState extends State<TrcPhotoPicker> {
  final ImagePicker _picker = ImagePicker();
  bool _busy = false;

  Future<void> _pick(ImageSource source, {bool multiple = false}) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      final List<Map<String, dynamic>> next = List<Map<String, dynamic>>.from(
        widget.photos,
      );

      if (source == ImageSource.gallery) {
        // Ambil foto dari galeri
        final List<XFile> files;

        if (multiple) {
          files = await _picker.pickMultiImage(
            imageQuality: 82,
            requestFullMetadata: false,
          );
        } else {
          final XFile? selected = await _picker.pickImage(
            source: ImageSource.gallery,
            imageQuality: 82,
            requestFullMetadata: false,
          );

          files = selected == null ? <XFile>[] : <XFile>[selected];
        }

        if (files.isEmpty) return;

        for (final XFile file in files) {
          final bytes = await file.readAsBytes();

          if (bytes.isEmpty) {
            throw Exception('Isi foto ${file.name} tidak dapat dibaca.');
          }

          next.add(<String, dynamic>{
            'path': file.path,
            'bytes': bytes,
            'name': file.name,
            'caption': '',
            'at': DateTime.now().toIso8601String(),
            'location': widget.gpsText,
          });
        }
      } else {
        // Ambil foto dari kamera
        final XFile? file = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 82,
          requestFullMetadata: false,
        );

        if (file == null) return;

        final bytes = await file.readAsBytes();

        if (bytes.isEmpty) {
          throw Exception('Foto dari kamera tidak dapat dibaca.');
        }

        next.add(<String, dynamic>{
          'path': file.path,
          'bytes': bytes,
          'name': file.name,
          'caption': '',
          'at': DateTime.now().toIso8601String(),
          'location': widget.gpsText,
        });
      }

      // Kirim foto yang dipilih ke form
      widget.onChanged(next);
    } catch (error) {
      Get.snackbar(
        'Dokumentasi',
        'Tidak dapat mengambil foto: $error',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Row(
        children: <Widget>[
          Expanded(
            child: TrcButton(
              label: 'Ambil Foto',
              icon: Icons.camera_alt_outlined,
              variant: TrcButtonVariant.ghost,
              enabled: !_busy,
              onPressed: () => _pick(ImageSource.camera),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TrcButton(
              label: 'Pilih Galeri',
              icon: Icons.image_outlined,
              variant: TrcButtonVariant.ghost,
              enabled: !_busy,
              onPressed: () => _pick(ImageSource.gallery, multiple: true),
            ),
          ),
        ],
      ),
      if (_busy)
        const Padding(
          padding: EdgeInsets.only(top: 10),
          child: LinearProgressIndicator(color: TrcPalette.brand, minHeight: 2),
        ),
      if (widget.photos.isEmpty)
        Container(
          margin: const EdgeInsets.only(top: 11),
          padding: const EdgeInsets.symmetric(vertical: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              color: TrcPalette.line,
              style: BorderStyle.solid,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Belum ada foto',
            style: trcText(size: 11.5, color: TrcPalette.muted),
          ),
        )
      else
        ...widget.photos.asMap().entries.map((entry) {
          final int index = entry.key;
          final Map<String, dynamic> photo = entry.value;
          return Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              border: Border.all(color: TrcPalette.line),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: SizedBox(
                    width: 76,
                    height: 76,
                    child: _photoImage(photo),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TextFormField(
                        initialValue: photo['caption']?.toString() ?? '',
                        onChanged: (String value) {
                          final List<Map<String, dynamic>> updated =
                              List<Map<String, dynamic>>.from(widget.photos);
                          updated[index] = <String, dynamic>{
                            ...updated[index],
                            'caption': value,
                          };
                          widget.onChanged(updated);
                        },
                        decoration: InputDecoration(
                          hintText: 'Keterangan foto',
                          hintStyle: trcText(
                            size: 11.5,
                            color: TrcPalette.muted,
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 10,
                          ),
                          filled: true,
                          fillColor: TrcPalette.soft,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: TrcPalette.line,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${_fmtPhotoDate(photo['at']?.toString())} • ${photo['location'] ?? 'lokasi tidak tersedia'}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: trcText(size: 9.5, color: TrcPalette.muted),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            final List<Map<String, dynamic>> updated =
                                List<Map<String, dynamic>>.from(widget.photos)
                                  ..removeAt(index);
                            widget.onChanged(updated);
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 15,
                            color: Colors.red,
                          ),
                          label: Text(
                            'Hapus',
                            style: trcText(
                              size: 10,
                              weight: FontWeight.w700,
                              color: Colors.red,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
    ],
  );

  Widget _photoImage(Map<String, dynamic> photo) {
    final bytes = photo['bytes'];

    if (bytes is! List<int> || bytes.isEmpty) {
      return Container(
        color: TrcPalette.soft,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: TrcPalette.muted,
        ),
      );
    }

    return Image.memory(
      Uint8List.fromList(bytes),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: TrcPalette.soft,
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image_outlined, color: TrcPalette.muted),
      ),
    );
  }

  String _fmtPhotoDate(String? value) {
    final DateTime? date = DateTime.tryParse(value ?? '')?.toLocal();
    if (date == null) return 'Waktu tidak tersedia';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

Future<void> showTrcOutboxSheet(BuildContext context) async {
  final TrcStore store = Get.find<TrcStore>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) => SafeArea(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetContext).size.height * .82,
        ),
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: TrcPalette.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Status koneksi & pengiriman',
              style: trcText(
                size: 17,
                weight: FontWeight.w800,
                color: TrcPalette.navy,
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: TrcPalette.soft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      store.online.value
                          ? Icons.wifi_rounded
                          : Icons.wifi_off_rounded,
                      color: TrcPalette.navy,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        store.online.value
                            ? 'Online (simulasi prototipe)'
                            : 'Offline',
                        style: trcText(
                          size: 12,
                          weight: FontWeight.w800,
                          color: TrcPalette.navy,
                        ),
                      ),
                    ),
                    Switch(
                      value: store.online.value,
                      activeColor: TrcPalette.navy,
                      onChanged: store.setOnline,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Pengaturan jaringan ini digunakan untuk simulasi prototipe, belum terhubung ke API BPBD.',
              style: trcText(size: 10.5, color: TrcPalette.muted),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Obx(
                () => store.outbox.isEmpty
                    ? Center(
                        child: Text(
                          'Belum ada antrean pengiriman.',
                          style: trcText(size: 12, color: TrcPalette.muted),
                        ),
                      )
                    : ListView.separated(
                        itemCount: store.outbox.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, int index) {
                          final TrcOutboxItem item = store.outbox[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: TrcPalette.line),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        item.label,
                                        style: trcText(
                                          size: 12,
                                          weight: FontWeight.w800,
                                          color: TrcPalette.navy,
                                        ),
                                      ),
                                    ),
                                    TrcStatusPill(
                                      label: item.status,
                                      tone: trcSyncTone(item.status),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${item.taskNo} • ${store.formatDateTime(item.at)}',
                                  style: trcText(
                                    size: 10.5,
                                    color: TrcPalette.muted,
                                  ),
                                ),
                                if (item.status == 'Gagal Mengirim')
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: () => store.retry(item.id),
                                      icon: const Icon(Icons.refresh, size: 16),
                                      label: Text(
                                        'Kirim ulang',
                                        style: trcText(
                                          size: 11,
                                          weight: FontWeight.w800,
                                          color: TrcPalette.navy,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
