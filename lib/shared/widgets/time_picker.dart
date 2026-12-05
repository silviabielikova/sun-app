import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../extensions/time_of_day_formatting.dart';

class TimePicker extends StatefulWidget {
  const TimePicker({
    super.key,
    required this.time,
    required this.now,
    required this.onChanged,
    this.stepMinutes = _defaultStepMinutes,
  }) : assert(
         stepMinutes > 0 && stepMinutes <= _minutesPerDay,
         'step must be between 1 and $_minutesPerDay',
       );

  static const int _defaultStepMinutes = 30;
  static const int _minutesPerHour = 60;
  static const int _hoursPerDay = 24;
  static const int _minutesPerDay = _hoursPerDay * _minutesPerHour;

  final TimeOfDay time;
  final TimeOfDay now;
  final ValueChanged<TimeOfDay> onChanged;
  final int stepMinutes;

  @override
  State<TimePicker> createState() => _TimePickerState();
}

class _TimePickerState extends State<TimePicker> {
  static const double _tickSlotWidth = 40;
  static const double _rulerHeight = 40;
  static const double _majorTickHeight = 20;
  static const double _minorTickHeight = 14;
  static const double _tickWidth = 1.5;
  static const double _tickRadius = 1;
  static const double _tickLabelGap = 2;
  static const double _centerNeedleWidth = 2.5;
  static const double _centerNeedleHeight = 26;
  static const double _centerNeedleRadius = 2;
  static const double _majorTickAlpha = 0.7;
  static const double _minorTickAlpha = 0.3;
  static const double _hourLabelFontSize = 10;
  static const double _sectionSpacing = 6;
  static const double _resetIconSize = 18;
  static const EdgeInsets _headerButtonPadding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 4,
  );
  static const Duration _snapDuration = Duration(milliseconds: 80);

  late final FixedExtentScrollController _controller;

  int get _slotCount => TimePicker._minutesPerDay ~/ widget.stepMinutes;

  int _indexFor(TimeOfDay t) {
    final totalMinutes = t.hour * TimePicker._minutesPerHour + t.minute;
    return (totalMinutes / widget.stepMinutes).round().clamp(0, _slotCount - 1);
  }

  TimeOfDay _timeFor(int index) {
    final totalMinutes = index * widget.stepMinutes;
    return TimeOfDay(
      hour: totalMinutes ~/ TimePicker._minutesPerHour,
      minute: totalMinutes % TimePicker._minutesPerHour,
    );
  }

  void _snapTo(int index) {
    _controller.animateToItem(
      index.clamp(0, _slotCount - 1),
      duration: _snapDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _onSlotSelected(int index) {
    HapticFeedback.selectionClick();
    widget.onChanged(_timeFor(index));
  }

  @override
  void initState() {
    super.initState();
    _controller = FixedExtentScrollController(
      initialItem: _indexFor(widget.time),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedIndex = _indexFor(widget.time);
    final nowIndex = _indexFor(widget.now);

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: _sectionSpacing,
      children: [
        _buildSelectedTimeButton(
          theme,
          isNow: selectedIndex == nowIndex,
          nowIndex: nowIndex,
        ),
        _buildRuler(theme, selectedIndex),
      ],
    );
  }

  Widget _buildSelectedTimeButton(
    ThemeData theme, {
    required bool isNow,
    required int nowIndex,
  }) {
    return TextButton.icon(
      onPressed: isNow ? null : () => _snapTo(nowIndex),
      style: TextButton.styleFrom(
        backgroundColor: isNow
            ? Colors.transparent
            : theme.colorScheme.primaryContainer,
        foregroundColor: theme.colorScheme.onPrimaryContainer,
        disabledForegroundColor: theme.colorScheme.primary,
        padding: _headerButtonPadding,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      icon: isNow ? null : const Icon(Icons.history, size: _resetIconSize),
      iconAlignment: IconAlignment.end,
      label: Text(widget.time.formatted),
    );
  }

  Widget _buildRuler(ThemeData theme, int selectedIndex) {
    return SizedBox(
      height: _rulerHeight,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [_buildWheel(theme, selectedIndex), _buildNeedle(theme)],
      ),
    );
  }

  Widget _buildWheel(ThemeData theme, int selectedIndex) {
    return RotatedBox(
      quarterTurns: -1,
      child: ListWheelScrollView(
        controller: _controller,
        itemExtent: _tickSlotWidth,
        physics: const _MagneticWheelPhysics(parent: ClampingScrollPhysics()),
        onSelectedItemChanged: _onSlotSelected,
        children: [
          for (var i = 0; i < _slotCount; i++)
            _buildTickSlot(theme, index: i, isSelected: i == selectedIndex),
        ],
      ),
    );
  }

  Widget _buildNeedle(ThemeData theme) {
    return IgnorePointer(
      child: Container(
        width: _centerNeedleWidth,
        height: _centerNeedleHeight,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(_centerNeedleRadius),
        ),
      ),
    );
  }

  Widget _buildTickSlot(
    ThemeData theme, {
    required int index,
    required bool isSelected,
  }) {
    final slotTime = _timeFor(index);
    final isHour = slotTime.minute == 0;

    return RotatedBox(
      quarterTurns: 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _snapTo(index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: _tickLabelGap,
          children: [
            _buildTickLine(theme, isHour: isHour, isSelected: isSelected),
            if (isHour) _buildHourLabel(theme, slotTime.hour),
          ],
        ),
      ),
    );
  }

  Widget _buildTickLine(
    ThemeData theme, {
    required bool isHour,
    required bool isSelected,
  }) {
    final tickColor = isSelected
        ? Colors.transparent
        : theme.colorScheme.onSurface.withValues(
            alpha: isHour ? _majorTickAlpha : _minorTickAlpha,
          );

    return SizedBox(
      height: _majorTickHeight,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: _tickWidth,
          height: isHour ? _majorTickHeight : _minorTickHeight,
          decoration: BoxDecoration(
            color: tickColor,
            borderRadius: BorderRadius.circular(_tickRadius),
          ),
        ),
      ),
    );
  }

  Widget _buildHourLabel(ThemeData theme, int hour) {
    return Text(
      hour.toString().padLeft(2, '0'),
      style: theme.textTheme.labelSmall?.copyWith(
        fontSize: _hourLabelFontSize,
        color: theme.colorScheme.onSurfaceVariant,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      maxLines: 1,
      softWrap: false,
    );
  }
}

class _MagneticWheelPhysics extends FixedExtentScrollPhysics {
  const _MagneticWheelPhysics({super.parent});

  static const double _velocityDampingFactor = 0.30;

  @override
  _MagneticWheelPhysics applyTo(ScrollPhysics? ancestor) =>
      _MagneticWheelPhysics(parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) => super.createBallisticSimulation(
    position,
    velocity * _velocityDampingFactor,
  );
}
