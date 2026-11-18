// Automatic FlutterFlow imports
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/actions/actions.dart' as action_blocks;
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:syncfusion_flutter_charts/charts.dart';

class ColumnChart extends StatefulWidget {
  const ColumnChart({
    super.key,
    required this.chartData,
    required this.seriesPerView, // Added required seriesPerView parameter
    this.width,
    this.height,
    this.chartTitle,
    this.chartTitleFontSize,
    this.maleColor = const Color.fromARGB(255, 6, 84, 147),
    this.femaleColor = const Color.fromARGB(255, 11, 135, 236),
    this.totalColor = const Color.fromARGB(255, 70, 176, 67),
    this.tooltipBackColor = Colors.white,
    this.tooltipTextColor = Colors.black,
    this.textOnBarsColor = Colors.black,
    this.textOnBarsFontSize = 12.0,
    this.xyLabelsColor,
    this.chartTitleColor,
    this.buttonActiveColor,
    this.buttonInactiveColor,
    this.activeDotColor,
    this.inactiveDotsColor,
    this.gridLinesColors,
    this.xLabel,
    this.yLabel,
  });

  final List<ChartDataStruct> chartData;
  final int seriesPerView; // New parameter
  final double? width;
  final double? height;
  final String? chartTitle;
  final double? chartTitleFontSize;
  final Color maleColor;
  final Color femaleColor;
  final Color totalColor;
  final Color tooltipBackColor;
  final Color tooltipTextColor;
  final Color textOnBarsColor;
  final double textOnBarsFontSize;
  final Color? xyLabelsColor;
  final Color? chartTitleColor;
  final Color? buttonActiveColor;
  final Color? buttonInactiveColor;
  final Color? activeDotColor;
  final Color? inactiveDotsColor;
  final Color? gridLinesColors;
  final String? xLabel;
  final String? yLabel;

  @override
  State<ColumnChart> createState() => _ColumnChartState();
}

class _ColumnChartState extends State<ColumnChart> {
  late TooltipBehavior _tooltipBehavior;
  int _startIndex = 0;

  @override
  void initState() {
    super.initState();
    _tooltipBehavior = TooltipBehavior(
      enable: true,
      color: widget.tooltipBackColor,
      textStyle: TextStyle(color: widget.tooltipTextColor),
      builder: (dynamic data, dynamic point, dynamic series, int pointIndex,
          int seriesIndex) {
        final isMale = seriesIndex == 0;
        final isFemale = seriesIndex == 1;
        final isTotal = seriesIndex == 2;
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: widget.tooltipBackColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.xTitle,
                style: TextStyle(
                  color: widget.tooltipTextColor,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.left,
              ),
              const Divider(height: 8, color: Colors.grey),
              Row(
                children: [
                  CircleAvatar(
                    radius: 5,
                    backgroundColor: isMale
                        ? widget.maleColor
                        : isFemale
                            ? widget.femaleColor
                            : widget.totalColor,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isMale
                        ? 'Male: ${data.yMale}'
                        : isFemale
                            ? 'Female: ${data.yFemale}'
                            : 'Total: ${data.yTotal}',
                    style: TextStyle(
                      color: widget.tooltipTextColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  List<ChartDataStruct> get _visibleData =>
      widget.chartData.skip(_startIndex).take(widget.seriesPerView).toList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.chartTitle != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              widget.chartTitle!,
              style: TextStyle(
                fontSize: widget.chartTitleFontSize ?? 16,
                color: widget.chartTitleColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        Expanded(
          child: SfCartesianChart(
            primaryXAxis: CategoryAxis(
              title: AxisTitle(
                text: widget.xLabel,
                textStyle: TextStyle(color: widget.xyLabelsColor),
              ),
              labelIntersectAction: AxisLabelIntersectAction.wrap,
              maximumLabelWidth: 50,
              majorGridLines: MajorGridLines(
                color: widget.gridLinesColors,
              ),
            ),
            primaryYAxis: NumericAxis(
              minimum: 0,
              maximum: 110,
              interval: 10,
              title: AxisTitle(
                text: widget.yLabel,
                textStyle: TextStyle(color: widget.xyLabelsColor),
              ),
              majorTickLines: MajorTickLines(size: 0),
              axisLine: AxisLine(width: 0),
              majorGridLines: MajorGridLines(
                color: widget.gridLinesColors,
              ),
            ),
            tooltipBehavior: _tooltipBehavior,
            series: <CartesianSeries<ChartDataStruct, String>>[
              ColumnSeries<ChartDataStruct, String>(
                dataSource: _visibleData,
                xValueMapper: (data, _) => data.xTitle,
                yValueMapper: (data, _) =>
                    ((data.yMale / data.total) * 100).toDouble(),
                name: 'Male',
                color: widget.maleColor,
                dataLabelSettings: DataLabelSettings(
                  isVisible: true,
                  builder: (dynamic data, dynamic point, dynamic series,
                      int pointIndex, int seriesIndex) {
                    final percentage =
                        ((data.yMale / data.total) * 100).toStringAsFixed(1);
                    return Text(
                      '$percentage%',
                      style: TextStyle(
                        color: widget.textOnBarsColor,
                        fontSize: widget.textOnBarsFontSize,
                      ),
                    );
                  },
                ),
              ),
              ColumnSeries<ChartDataStruct, String>(
                dataSource: _visibleData,
                xValueMapper: (data, _) => data.xTitle,
                yValueMapper: (data, _) =>
                    ((data.yFemale / data.total) * 100).toDouble(),
                name: 'Female',
                color: widget.femaleColor,
                dataLabelSettings: DataLabelSettings(
                  isVisible: true,
                  builder: (dynamic data, dynamic point, dynamic series,
                      int pointIndex, int seriesIndex) {
                    final percentage =
                        ((data.yFemale / data.total) * 100).toStringAsFixed(1);
                    return Text(
                      '$percentage%',
                      style: TextStyle(
                        color: widget.textOnBarsColor,
                        fontSize: widget.textOnBarsFontSize,
                      ),
                    );
                  },
                ),
              ),
              ColumnSeries<ChartDataStruct, String>(
                dataSource: _visibleData,
                xValueMapper: (data, _) => data.xTitle,
                yValueMapper: (data, _) =>
                    ((data.yTotal / data.total) * 100).toDouble(),
                name: 'Total',
                color: widget.totalColor,
                dataLabelSettings: DataLabelSettings(
                  isVisible: true,
                  builder: (dynamic data, dynamic point, dynamic series,
                      int pointIndex, int seriesIndex) {
                    final percentage =
                        ((data.yTotal / data.total) * 100).toStringAsFixed(1);
                    return Text(
                      '$percentage%',
                      style: TextStyle(
                        color: widget.textOnBarsColor,
                        fontSize: widget.textOnBarsFontSize,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 1),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              color: _startIndex > 0
                  ? widget.buttonActiveColor
                  : widget.buttonInactiveColor,
              onPressed: _startIndex > 0
                  ? () {
                      setState(() {
                        _startIndex = (_startIndex - widget.seriesPerView)
                            .clamp(0, widget.chartData.length);
                      });
                    }
                  : null,
            ),
            Row(
              children: List.generate(
                (widget.chartData.length / widget.seriesPerView).ceil(),
                (index) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: CircleAvatar(
                    radius: 4,
                    backgroundColor: _startIndex / widget.seriesPerView == index
                        ? widget.activeDotColor
                        : widget.inactiveDotsColor,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward),
              color:
                  _startIndex + widget.seriesPerView < widget.chartData.length
                      ? widget.buttonActiveColor
                      : widget.buttonInactiveColor,
              onPressed:
                  _startIndex + widget.seriesPerView < widget.chartData.length
                      ? () {
                          setState(() {
                            _startIndex = (_startIndex + widget.seriesPerView)
                                .clamp(0, widget.chartData.length);
                          });
                        }
                      : null,
            ),
          ],
        ),
      ],
    );
  }
}