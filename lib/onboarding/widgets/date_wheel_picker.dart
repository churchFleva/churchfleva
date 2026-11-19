import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import '../l10n.dart';
import 'onboarding_ui.dart';

/// Day, month and year wheels in a bottom sheet: quicker than paging a
/// calendar back decades to a birthday. Returns null when dismissed.
///
/// [showAge] adds "35 years" under the date, for birthdays.
Future<DateTime?> showDateWheelPicker(
  BuildContext context, {
  required String title,
  DateTime? initial,
  required DateTime first,
  required DateTime last,
  bool showAge = false,
}) {
  final c = OnbColors.of(context);
  final start = _clamp(initial ?? DateTime(last.year - 25, 1, 1), first, last);
  return showModalBottomSheet<DateTime>(
    context: context,
    backgroundColor: c.surface,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _DateWheelSheet(
      title: title,
      initial: start,
      first: first,
      last: last,
      showAge: showAge,
    ),
  );
}

DateTime _clamp(DateTime d, DateTime first, DateTime last) {
  final day = DateTime(d.year, d.month, d.day);
  final lo = DateTime(first.year, first.month, first.day);
  final hi = DateTime(last.year, last.month, last.day);
  if (day.isBefore(lo)) return lo;
  if (day.isAfter(hi)) return hi;
  return day;
}

int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

const _monthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];
const _monthsSw = [
  'Januari', 'Februari', 'Machi', 'Aprili', 'Mei', 'Juni', 'Julai', //
  'Agosti', 'Septemba', 'Oktoba', 'Novemba', 'Desemba',
];

class _DateWheelSheet extends StatefulWidget {
  const _DateWheelSheet({
    required this.title,
    required this.initial,
    required this.first,
    required this.last,
    required this.showAge,
  });

  final String title;
  final DateTime initial;
  final DateTime first;
  final DateTime last;
  final bool showAge;

  @override
  State<_DateWheelSheet> createState() => _DateWheelSheetState();
}

class _DateWheelSheetState extends State<_DateWheelSheet> {
  late int _day = widget.initial.day;
  late int _month = widget.initial.month;
  late int _year = widget.initial.year;

  late final _dayCtrl = FixedExtentScrollController(initialItem: _day - 1);
  late final _monthCtrl =
      FixedExtentScrollController(initialItem: _month - 1);
  late final _yearCtrl =
      FixedExtentScrollController(initialItem: _year - widget.first.year);

  DateTime get _date => DateTime(_year, _month, _day);

  @override
  void dispose() {
    _dayCtrl.dispose();
    _monthCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  /// Keeps the day valid for the month and the date inside the range,
  /// moving the wheels when it has to.
  void _settle() {
    final maxDay = _daysIn(_year, _month);
    if (_day > maxDay) _day = maxDay;
    final clamped = _clamp(_date, widget.first, widget.last);
    final moved = clamped != _date;
    _day = clamped.day;
    _month = clamped.month;
    _year = clamped.year;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      void sync(FixedExtentScrollController ctrl, int item) {
        if (ctrl.hasClients && ctrl.selectedItem != item) {
          ctrl.animateToItem(item,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic);
        }
      }

      sync(_dayCtrl, _day - 1);
      if (moved) {
        sync(_monthCtrl, _month - 1);
        sync(_yearCtrl, _year - widget.first.year);
      }
    });
  }

  String _readout(BuildContext context) {
    final months = isSwahili(context) ? _monthsSw : _monthsEn;
    return '$_day ${months[_month - 1]} $_year';
  }

  String? _age(BuildContext context) {
    if (!widget.showAge) return null;
    final now = DateTime.now();
    var years = now.year - _year;
    if (now.month < _month || (now.month == _month && now.day < _day)) {
      years--;
    }
    if (years < 0) return null;
    return tr(
      context,
      years == 1 ? '1 year old' : '$years years old',
      'Miaka $years',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final months = isSwahili(context) ? _monthsSw : _monthsEn;
    final age = _age(context);
    final years = widget.last.year - widget.first.year + 1;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: TextStyle(
                color: c.muted,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _readout(context),
              style: TextStyle(
                color: c.text,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            if (age != null) ...[
              const SizedBox(height: 2),
              Text(age, style: TextStyle(color: c.primary, fontSize: 14)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: Stack(
                children: [
                  // Band behind the selected row.
                  Center(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: c.surfaceAlt,
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  ScrollConfiguration(
                    // Let a mouse drag the wheels too (web and desktop).
                    behavior: ScrollConfiguration.of(context).copyWith(
                      dragDevices: PointerDeviceKind.values.toSet(),
                      scrollbars: false,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _Wheel(
                            controller: _dayCtrl,
                            count: _daysIn(_year, _month),
                            selected: _day - 1,
                            label: (i) => '${i + 1}',
                            onChanged: (i) {
                              _day = i + 1;
                              _settle();
                            },
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: _Wheel(
                            controller: _monthCtrl,
                            count: 12,
                            selected: _month - 1,
                            label: (i) => months[i],
                            onChanged: (i) {
                              _month = i + 1;
                              _settle();
                            },
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: _Wheel(
                            controller: _yearCtrl,
                            count: years,
                            selected: _year - widget.first.year,
                            label: (i) => '${widget.first.year + i}',
                            onChanged: (i) {
                              _year = widget.first.year + i;
                              _settle();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: tr(context, 'Cancel', 'Ghairi'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    label: tr(context, 'Done', 'Sawa'),
                    onPressed: () => Navigator.of(context).pop(_date),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Wheel extends StatelessWidget {
  const _Wheel({
    required this.controller,
    required this.count,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  final FixedExtentScrollController controller;
  final int count;
  final int selected;
  final String Function(int) label;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 46,
      diameterRatio: 1.8,
      perspective: 0.003,
      overAndUnderCenterOpacity: 0.55,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: count,
        builder: (context, i) {
          final on = i == selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => controller.animateToItem(i,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic),
            child: Center(
              child: Text(
                label(i),
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: TextStyle(
                  color: on ? c.text : c.muted,
                  fontSize: on ? 18 : 16,
                  fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
