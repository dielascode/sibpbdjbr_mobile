import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/pusdalop_models.dart';

/// Warna diperkirakan dari screenshot Figma. Kalau ada yang beda dengan
/// Figma, cukup ubah di sini, semua layar Pusdalops ikut berubah.
class PdColors {
  static const orange = Color(0xFFFF6B00);
  static const orangeSoft = Color(0xFFFFF3E8);
  static const orangeBorder = Color(0xFFFFE0C7);
  static const navy = Color(0xFF12385F);
  static const navyDark = Color(0xFF0F2A47);
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const surface = Color(0xFFF8FAFC);
  static const chip = Color(0xFFF1F5F9);
  static const border = Color(0xFFE2E8F0);
  static const blueSoft = Color(0xFFE8F0FA);
}

class PdText {
  static TextStyle inter(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = PdColors.ink,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
}

OutlineInputBorder _pdBorder(Color c, [double r = 12]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(r),
      borderSide: BorderSide(color: c),
    );

/// Header layar: tombol kembali + judul + subjudul + (opsional) chip status.
class PdHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;
  final bool boldTitle;
  final VoidCallback? onBack;

  const PdHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.boldTitle = true,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: PdColors.border)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onBack ?? () => Get.back(),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: PdColors.chip,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.arrow_back,
                  size: 20, color: PdColors.ink),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: PdText.inter(
                    boldTitle ? 18 : 20,
                    weight: boldTitle ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: PdText.inter(12, color: PdColors.muted),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Chip "Respon Aktif".
class PdStatusChip extends StatelessWidget {
  final String label;
  const PdStatusChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: PdColors.orangeSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PdColors.orangeBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: PdColors.orange,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: PdText.inter(11,
                weight: FontWeight.w700, color: PdColors.orange, height: 1.3),
          ),
        ],
      ),
    );
  }
}

class PdCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const PdCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PdColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Baris judul di dalam kartu: ikon + judul + tombol aksi, lalu garis pemisah.
class PdCardHeader extends StatelessWidget {
  final String title;
  final String buttonLabel;
  final Color buttonColor;
  final VoidCallback? onPressed;
  final bool loading;

  const PdCardHeader({
    super.key,
    required this.title,
    required this.buttonLabel,
    required this.buttonColor,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Icon(Icons.description_outlined,
                size: 16, color: PdColors.orange),
            const SizedBox(width: 6),
            Expanded(
              child: Text(title,
                  style: PdText.inter(15, weight: FontWeight.w700)),
            ),
            Material(
              color: buttonColor,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: loading ? null : onPressed,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  child: loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          buttonLabel,
                          style: PdText.inter(13,
                              weight: FontWeight.w500, color: Colors.white),
                        ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: PdColors.border),
      ],
    );
  }
}

class PdFieldLabel extends StatelessWidget {
  final String text;
  const PdFieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: PdText.inter(12, color: PdColors.muted)),
    );
  }
}

/// Kotak nilai baca-saja (abu muda, border tipis).
class PdBox extends StatelessWidget {
  final Widget child;
  final double height;

  const PdBox({super.key, required this.child, this.height = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: PdColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PdColors.border),
      ),
      child: child,
    );
  }
}

/// Field teks. `editable=false` = tampilan baca-saja yang tetap sama bentuknya.
class PdTextInput extends StatelessWidget {
  final TextEditingController controller;
  final bool editable;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? hint;

  const PdTextInput({
    super.key,
    required this.controller,
    required this.editable,
    this.maxLines = 1,
    this.keyboardType,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final multi = maxLines > 1;
    return TextField(
      controller: controller,
      readOnly: !editable,
      enableInteractiveSelection: editable,
      showCursor: editable,
      maxLines: maxLines,
      minLines: maxLines,
      keyboardType: keyboardType,
      cursorColor: PdColors.orange,
      style: PdText.inter(13, height: multi ? 1.55 : null),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: PdColors.surface,
        hintText: hint,
        hintStyle: PdText.inter(13, color: PdColors.muted),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: multi ? 14 : 13,
        ),
        border: _pdBorder(PdColors.border),
        enabledBorder: _pdBorder(PdColors.border),
        focusedBorder: _pdBorder(editable ? PdColors.orange : PdColors.border),
      ),
    );
  }
}

/// Stepper  [-] 1 [+]  untuk angka kerusakan.
class PdStepper extends StatelessWidget {
  final int value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const PdStepper({
    super.key,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  Widget _btn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5),
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: PdColors.navyDark,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Icon(icon, size: 14, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: PdColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PdColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _btn(Icons.remove, onMinus),
          Text('$value', style: PdText.inter(13)),
          _btn(Icons.add, onPlus),
        ],
      ),
    );
  }
}

/// Tombol oranye lebar penuh (mis. "Buat & Unduh File").
class PdPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;

  const PdPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: PdColors.orange,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0x99FF6B00),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: PdText.inter(15,
                        weight: FontWeight.w500, color: Colors.white),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Bottom sheet pilihan (jenis bencana, kecamatan, status).
class PdPilihanSheet extends StatelessWidget {
  final String judul;
  final List<String> opsi;
  final String terpilih;

  const PdPilihanSheet({
    super.key,
    required this.judul,
    required this.opsi,
    required this.terpilih,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(judul,
                    style: PdText.inter(16, weight: FontWeight.w700)),
              ),
            ),
            const Divider(height: 1, color: PdColors.border),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: opsi.length,
                itemBuilder: (_, i) {
                  final o = opsi[i];
                  final aktif = o == terpilih;
                  return ListTile(
                    title: Text(
                      o,
                      style: PdText.inter(
                        14,
                        weight: aktif ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    trailing: aktif
                        ? const Icon(Icons.check, color: PdColors.orange)
                        : null,
                    onTap: () => Get.back(result: o),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tile foto lapangan dengan badge jam, dan tombol hapus saat mode ubah.
class PdFotoTile extends StatelessWidget {
  final FotoLapangan foto;
  final VoidCallback? onDelete;

  const PdFotoTile({super.key, required this.foto, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (foto.url != null)
            Image.network(
              foto.url!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const _FotoPlaceholder(),
            )
          else
            const _FotoPlaceholder(),
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0x990F172A),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                foto.waktu,
                style: GoogleFonts.robotoMono(
                  fontSize: 9,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          if (onDelete != null)
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: onDelete,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: PdColors.orange,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(Icons.delete,
                      size: 12, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FotoPlaceholder extends StatelessWidget {
  const _FotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9AAABB), Color(0xFF5E7083)],
        ),
      ),
      child: Center(
        child: Icon(Icons.image_outlined, color: Colors.white70, size: 32),
      ),
    );
  }
}
