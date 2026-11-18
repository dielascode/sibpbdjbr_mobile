import 'package:flutter/material.dart';

import '../models/logistic_models.dart';

class LogisticAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final VoidCallback? onBack;
  final bool dark;

  const LogisticAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const <Widget>[],
    this.showBack = true,
    this.onBack,
    this.dark = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : logisticNavy;
    return AppBar(
      elevation: 0,
      backgroundColor: dark ? logisticNavy : Colors.white,
      foregroundColor: fg,
      automaticallyImplyLeading: false,
      titleSpacing: showBack ? 0 : 18,
      leading: showBack
          ? IconButton(
              onPressed: onBack ?? () => Navigator.maybePop(context),
              icon: Icon(Icons.arrow_back_rounded, color: fg),
              tooltip: 'Kembali',
            )
          : null,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: dark ? Colors.white70 : logisticMute,
              ),
            ),
          ],
        ],
      ),
      actions: actions,
      bottom: dark
          ? null
          : const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, thickness: 1, color: logisticLine),
            ),
    );
  }
}

class LogisticBody extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const LogisticBody({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 24),
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const BouncingScrollPhysics(),
    padding: padding,
    child: child,
  );
}

class LogisticCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  const LogisticCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: borderColor ?? logisticLine),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: box,
      ),
    );
  }
}

class LogisticSectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const LogisticSectionTitle(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: logisticNavy,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: logisticOrange,
              padding: const EdgeInsets.symmetric(horizontal: 5),
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
      ],
    ),
  );
}

class LogisticBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;
  const LogisticBadge(
    this.label, {
    super.key,
    required this.background,
    required this.foreground,
    this.icon,
  });

  factory LogisticBadge.stock(String status) {
    switch (status) {
      case 'empty':
        return const LogisticBadge(
          'Kosong',
          background: logisticBad50,
          foreground: logisticBad,
        );
      case 'low':
        return const LogisticBadge(
          'Menipis',
          background: logisticOrange50,
          foreground: Color(0xFFA84D00),
        );
      default:
        return const LogisticBadge(
          'Normal',
          background: logisticOk50,
          foreground: logisticOk,
        );
    }
  }

  factory LogisticBadge.notice(String kind) {
    switch (kind) {
      case 'expired':
        return const LogisticBadge(
          'Kedaluwarsa',
          background: logisticBad50,
          foreground: logisticBad,
        );
      case 'critical':
        return const LogisticBadge(
          'Kritis',
          background: logisticBad50,
          foreground: logisticBad,
        );
      case 'soon':
        return const LogisticBadge(
          'Segera',
          background: logisticOrange50,
          foreground: Color(0xFFA84D00),
        );
      case 'watch':
        return const LogisticBadge(
          'Perlu dipantau',
          background: logisticWarn50,
          foreground: logisticWarn,
        );
      case 'empty':
        return const LogisticBadge(
          'Kosong',
          background: logisticBad50,
          foreground: logisticBad,
        );
      case 'low':
        return const LogisticBadge(
          'Menipis',
          background: logisticOrange50,
          foreground: Color(0xFFA84D00),
        );
      default:
        return const LogisticBadge(
          'Aman',
          background: logisticOk50,
          foreground: logisticOk,
        );
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: foreground,
          ),
        ),
      ],
    ),
  );
}

class LogisticPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outline;
  final bool expanded;
  final bool busy;
  const LogisticPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outline = false,
    this.expanded = true,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = SizedBox(
      height: 48,
      child: outline
          ? OutlinedButton.icon(
              onPressed: busy ? null : onPressed,
              icon: icon == null
                  ? const SizedBox.shrink()
                  : Icon(icon, size: 18),
              label: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: logisticNavy,
                side: const BorderSide(color: logisticLine),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            )
          : ElevatedButton.icon(
              onPressed: busy ? null : onPressed,
              icon: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : (icon == null
                        ? const SizedBox.shrink()
                        : Icon(icon, size: 18)),
              label: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: logisticNavy,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
    );
    return expanded ? SizedBox(width: double.infinity, child: child) : child;
  }
}

class LogisticTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? error;
  final TextInputType keyboardType;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;
  final bool requiredField;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  const LogisticTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.error,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.requiredField = false,
    this.obscureText = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: logisticMute,
          ),
          children: <InlineSpan>[
            TextSpan(text: label),
            if (requiredField)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: logisticBad),
              ),
          ],
        ),
      ),
      const SizedBox(height: 7),
      TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        readOnly: readOnly,
        onTap: onTap,
        obscureText: obscureText,
        onChanged: onChanged,
        style: const TextStyle(
          fontSize: 13,
          color: logisticInk,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9BA7B5)),
          errorText: error,
          suffixIcon: suffix,
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: logisticLine),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: logisticLine),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: logisticNavy, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: logisticBad),
          ),
        ),
      ),
    ],
  );
}

class LogisticDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? error;
  final bool requiredField;
  final bool enabled;
  const LogisticDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.error,
    this.requiredField = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: logisticMute,
          ),
          children: <InlineSpan>[
            TextSpan(text: label),
            if (requiredField)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: logisticBad),
              ),
          ],
        ),
      ),
      const SizedBox(height: 7),
      DropdownButtonFormField<T>(
        value: value,
        isExpanded: true,
        items: items,
        onChanged: enabled ? onChanged : null,
        style: const TextStyle(
          fontSize: 12,
          color: logisticInk,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          errorText: error,
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: logisticLine),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: logisticLine),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: logisticNavy, width: 1.5),
          ),
        ),
      ),
    ],
  );
}

class LogisticBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const LogisticBottomNav({
    super.key,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const icons = <IconData>[
      Icons.space_dashboard_rounded,
      Icons.inventory_2_rounded,
      Icons.history_rounded,
      Icons.person_rounded,
    ];
    const labels = <String>['Dashboard', 'Stok', 'Riwayat', 'Akun'];
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: logisticLine)),
        ),
        child: Row(
          children: List<Widget>.generate(4, (i) {
            final active = index == i;
            return Expanded(
              child: InkWell(
                onTap: () => onTap(i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 45,
                      height: 29,
                      decoration: BoxDecoration(
                        color: active ? logisticOrange50 : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        icons[i],
                        size: 19,
                        color: active ? logisticNavy : logisticMute,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: active ? logisticNavy : logisticMute,
                      ),
                    ),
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

void logisticMessage(
  BuildContext context,
  String message, {
  bool error = false,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? logisticBad : logisticNavy,
    ),
  );
}
