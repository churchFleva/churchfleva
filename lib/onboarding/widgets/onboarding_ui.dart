import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';
import '../onboarding_repository.dart';
import '../onboarding_session.dart';

/// Colour tokens for the onboarding screens, readable in light and dark.
class OnbColors {
  const OnbColors._({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.line,
    required this.text,
    required this.muted,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.warn,
    required this.danger,
    required this.isDark,
  });

  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color line;
  final Color text;
  final Color muted;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color warn;
  final Color danger;
  final bool isDark;

  static const _light = OnbColors._(
    bg: Color(0xFFF6FAFB),
    surface: Colors.white,
    surfaceAlt: Color(0xFFEDF7FA),
    line: Color(0xFFE2E8F0),
    text: Color(0xFF0F172A),
    muted: Color(0xFF64748B),
    primary: Color(0xFF094859),
    onPrimary: Colors.white,
    accent: Color(0xFF0A841F),
    warn: Color(0xFFB45309),
    danger: Color(0xFFDC2626),
    isDark: false,
  );

  // Brand teal lifted for dark surfaces (the deep #094859 disappears there).
  static const _dark = OnbColors._(
    bg: Color(0xFF0E181B),
    surface: Color(0xFF16252A),
    surfaceAlt: Color(0xFF1C3036),
    line: Color(0xFF27393F),
    text: Color(0xFFF0F8FA),
    muted: Color(0xFF94A3B8),
    primary: Color(0xFF2A9BB8),
    onPrimary: Colors.white,
    accent: Color(0xFF22A447),
    warn: Color(0xFFF59E0B),
    danger: Color(0xFFF87171),
    isDark: true,
  );

  static OnbColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;
}

/// Page frame shared by every onboarding screen: back button, optional step
/// progress, a heading, scrollable content and a sticky bottom action.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.step,
    this.steps,
    this.subStep,
    this.subSteps,
    this.onBack,
    this.children = const [],
    this.bottom,
    this.headerTrailing,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final int? step;
  final int? steps;

  /// Screens inside the current step, e.g. Tell us about you is 3 screens;
  /// the current segment of the bar fills as they're completed.
  final int? subStep;
  final int? subSteps;
  final VoidCallback? onBack;
  final List<Widget> children;
  final Widget? bottom;
  final Widget? headerTrailing;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
                  child: Row(
                    children: [
                      if (onBack != null)
                        IconButton(
                          tooltip: tr(context, 'Back', 'Rudi'),
                          onPressed: onBack,
                          icon: Icon(Icons.arrow_back_rounded, color: c.text),
                        )
                      else
                        const SizedBox(width: 48, height: 48),
                      const SizedBox(width: 4),
                      if (step != null && steps != null)
                        Expanded(
                          child: _StepBar(
                            step: step!,
                            steps: steps!,
                            fill: subStep == null || subSteps == null
                                ? 1
                                : subStep! / subSteps!,
                          ),
                        )
                      else
                        const Spacer(),
                      if (headerTrailing != null) ...[
                        const SizedBox(width: 8),
                        headerTrailing!,
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                    children: [
                      if (icon != null) ...[
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: c.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(icon, color: c.primary, size: 26),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      Text(
                        title,
                        style: TextStyle(
                          color: c.text,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          letterSpacing: -0.5,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            color: c.muted,
                            fontSize: 15,
                            height: 1.45,
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      ...children,
                    ],
                  ),
                ),
                if (bottom != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: bottom,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.steps, this.fill = 1});

  final int step;
  final int steps;

  /// How much of the current step's segment is filled (0-1).
  final double fill;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Semantics(
      label: tr(context, 'Step $step of $steps', 'Hatua $step kati ya $steps'),
      child: Row(
        children: [
          for (var i = 1; i <= steps; i++) ...[
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: SizedBox(
                  height: 4,
                  child: Stack(
                    children: [
                      Positioned.fill(child: ColoredBox(color: c.line)),
                      AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.centerLeft,
                        heightFactor: 1,
                        widthFactor: i < step
                            ? 1
                            : i == step
                                ? fill.clamp(0.0, 1.0)
                                : 0,
                        child: ColoredBox(color: c.primary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (i < steps) const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color ?? c.primary,
          foregroundColor: c.onPrimary,
          disabledBackgroundColor: c.line,
          disabledForegroundColor: c.muted,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
                  Flexible(child: Text(label, textAlign: TextAlign.center)),
                ],
              ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: c.text,
          side: BorderSide(color: c.line),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 19),
              const SizedBox(width: 8),
            ],
            Flexible(child: Text(label, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}

/// A titled group of related fields: a heading and the fields, no box.
class FieldCard extends StatelessWidget {
  const FieldCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    required this.children,
  });

  final String title;
  final String? subtitle;

  /// Kept for callers; not drawn, to keep screens calm.
  final IconData? icon;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: c.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          subtitle!,
                          style: TextStyle(color: c.muted, fontSize: 13.5),
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class OnbTextField extends StatelessWidget {
  const OnbTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.required = false,
    this.keyboardType,
    this.onChanged,
    this.errorText,
    this.maxLength,
    this.prefixIcon,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final int maxLines;
  final String label;
  final String? hint;
  final bool required;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final int? maxLength;
  final IconData? prefixIcon;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    OutlineInputBorder border(Color color, [double width = 1.2]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        maxLength: maxLength,
        maxLines: maxLines,
        textCapitalization: textCapitalization,
        textInputAction:
            maxLines > 1 ? TextInputAction.newline : textInputAction,
        style: TextStyle(color: c.text, fontSize: 16),
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          hintText: hint,
          errorText: errorText,
          counterText: '',
          prefixIcon:
              prefixIcon == null ? null : Icon(prefixIcon, color: c.muted),
          filled: true,
          fillColor: c.surface,
          labelStyle: TextStyle(color: c.muted),
          hintStyle: TextStyle(color: c.muted.withValues(alpha: 0.7)),
          border: border(c.line),
          enabledBorder: border(c.line),
          focusedBorder: border(c.primary, 1.6),
          errorBorder: border(c.danger),
          focusedErrorBorder: border(c.danger, 1.8),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}

/// A wrap of selectable chips; one choice at a time.
class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final List<T> options;
  final T? selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final option in options)
          _Chip(
            label: labelOf(option),
            selected: option == selected,
            onTap: () => onSelected(option),
            colors: c,
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.colors,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final OnbColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? c.primary : c.surface,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: selected ? c.primary : c.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : c.text,
                    fontSize: 14.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData privacyIcon(PrivacyLevel level) => switch (level) {
      PrivacyLevel.public => Icons.public_rounded,
      PrivacyLevel.members => Icons.groups_rounded,
      PrivacyLevel.leaders => Icons.shield_outlined,
      PrivacyLevel.seniorPastor => Icons.person_outline_rounded,
      PrivacyLevel.private => Icons.lock_outline_rounded,
    };

/// The one "Who can see this?" sheet, used by every profile field. Levels
/// run from most open to most closed. Returns null when dismissed.
Future<PrivacyLevel?> showPrivacySheet(
  BuildContext context, {
  required PrivacyLevel value,
}) {
  final c = OnbColors.of(context);
  return showModalBottomSheet<PrivacyLevel>(
    context: context,
    backgroundColor: c.surface,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                tr(ctx, 'Who can see this?', 'Nani anaweza kuona hii?'),
                style: TextStyle(
                  color: c.text,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                tr(ctx, 'From everyone down to only you.',
                    'Kuanzia kila mtu hadi wewe peke yako.'),
                style: TextStyle(color: c.muted, fontSize: 14),
              ),
            ),
            const SizedBox(height: 14),
            for (final level in PrivacyLevel.values)
              _PrivacyOption(
                level: level,
                selected: level == value,
                onTap: () => Navigator.of(ctx).pop(level),
              ),
          ],
        ),
      ),
    ),
  );
}

class _PrivacyOption extends StatelessWidget {
  const _PrivacyOption({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final PrivacyLevel level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected
            ? c.primary.withValues(alpha: c.isDark ? 0.18 : 0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected ? c.primary : c.surfaceAlt,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    privacyIcon(level),
                    size: 20,
                    color: selected ? c.onPrimary : c.muted,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        privacyLabel(context, level),
                        style: TextStyle(
                          color: c.text,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        privacyHint(context, level),
                        style: TextStyle(
                          color: c.muted,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: selected ? 1 : 0,
                  child: Icon(Icons.check_rounded, color: c.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Who can see this · Only me" row under a field; opens [showPrivacySheet].
class PrivacySelector extends StatelessWidget {
  const PrivacySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final PrivacyLevel value;
  final ValueChanged<PrivacyLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return InkWell(
      onTap: () async {
        final picked = await showPrivacySheet(context, value: value);
        if (picked != null) onChanged(picked);
      },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(Icons.visibility_outlined, size: 17, color: c.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tr(context, 'Who can see this', 'Nani anaweza kuona'),
                style: TextStyle(color: c.muted, fontSize: 14),
              ),
            ),
            Icon(privacyIcon(value), size: 16, color: c.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                privacyLabel(context, value),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            Icon(Icons.expand_more_rounded, size: 20, color: c.primary),
          ],
        ),
      ),
    );
  }
}

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.color,
  });

  final String text;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final tone = color ?? c.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: c.isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tone.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: tone, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: c.text, fontSize: 13.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen state: pending, approved, declined, and so on.
class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    this.details = const [],
    this.actions = const [],
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final List<Widget> details;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
              children: [
                Center(
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 46, color: color),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.muted, fontSize: 15, height: 1.45),
                ),
                const SizedBox(height: 24),
                ...details,
                for (final action in actions) ...[
                  action,
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Buttons that fake backend events while reviewing the flow. Hidden in
/// release builds unless the app is built with UI_PREVIEW=true.
class PreviewPanel extends StatelessWidget {
  const PreviewPanel({super.key, required this.actions});

  final Map<String, VoidCallback> actions;

  @override
  Widget build(BuildContext context) {
    // Simulated approvals only make sense on sample data.
    if (!OnboardingSession.previewTools ||
        !OnboardingRepository.instance.isSample) {
      return const SizedBox.shrink();
    }
    final c = OnbColors.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.warn.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.warn.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.science_outlined, size: 16, color: c.warn),
              const SizedBox(width: 6),
              Text(
                'Preview only: simulate what happens next',
                style: TextStyle(
                  color: c.warn,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in actions.entries)
                OutlinedButton(
                  onPressed: entry.value,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.warn,
                    side: BorderSide(color: c.warn.withValues(alpha: 0.6)),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(entry.key),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, required this.verified});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final color = verified ? c.accent : c.warn;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            verified ? Icons.verified_rounded : Icons.hourglass_top_rounded,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            verified
                ? tr(context, 'Verified', 'Imethibitishwa')
                : tr(context, 'Awaiting verification', 'Inasubiri uthibitisho'),
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// A church's photo, or its initials when it has none (or it fails to load).
class ChurchAvatar extends StatelessWidget {
  const ChurchAvatar({super.key, required this.church, this.size = 52});

  final Church church;
  final double size;

  /// "KLPT Mbezi Beach Branch" gives "MB": the denomination's acronym is
  /// skipped so churches don't all start with the same letter.
  static String initials(String name) {
    final words = name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final named = words.where((w) => w.length < 2 || w != w.toUpperCase());
    final pick = (named.isEmpty ? words : named).take(2);
    return pick.map((w) => w[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: c.primary.withValues(alpha: c.isDark ? 0.22 : 0.10),
      child: Text(
        initials(church.name),
        style: TextStyle(
          color: c.primary,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.32,
        ),
      ),
    );
    final url = church.photoUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: SizedBox(
        width: size,
        height: size,
        child: url == null || url.isEmpty
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : fallback,
              ),
      ),
    );
  }
}

/// A church in search results: a flat row, no card.
class ChurchCard extends StatelessWidget {
  const ChurchCard({
    super.key,
    required this.church,
    required this.onTap,
    this.distanceKm,
    this.denomination,
    this.showDivider = true,
  });

  final Church church;
  final VoidCallback onTap;
  final double? distanceKm;

  /// Shown in the shared app, where churches of many denominations mix.
  final String? denomination;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final statusColor = church.isVerified ? c.accent : c.warn;
    final place = [
      church.city,
      if (distanceKm != null)
        '${distanceKm!.toStringAsFixed(distanceKm! < 10 ? 1 : 0)} km',
    ].where((s) => s.isNotEmpty).join(' · ');
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border:
              showDivider ? Border(bottom: BorderSide(color: c.line)) : null,
        ),
        child: Row(
          children: [
            ChurchAvatar(church: church),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    church.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                    ),
                  ),
                  if (place.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      place,
                      style: TextStyle(color: c.muted, fontSize: 13.5),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (denomination != null) ...[
                        Flexible(
                          child: Text(
                            denomination!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.primary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text('  ·  ',
                            style: TextStyle(color: c.muted, fontSize: 12.5)),
                      ],
                      Icon(
                        church.isVerified
                            ? Icons.verified_rounded
                            : Icons.hourglass_top_rounded,
                        size: 14,
                        color: statusColor,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          church.isVerified
                              ? tr(context, 'Verified', 'Imethibitishwa')
                              : tr(context, 'Awaiting verification',
                                  'Inasubiri uthibitisho'),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }
}
