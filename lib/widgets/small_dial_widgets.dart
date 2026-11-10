part of '../clock_page.dart';

// Extension methods share the page State because the hover state stays in ClockPage.
// ignore_for_file: invalid_use_of_protected_member
extension _ClockPageSmallDials on _ClockPageState {
  void _clearSmallDialHoverState() {
    _hoveredYearIndex = null;
    _hoveredBranchIndex = null;
    _hoveredYunIndex = null;
    _hoveredShiIndex = null;
    _hoveredHexagramIndex = null;
    _isFirstDialHovered = false;
    _isSecondDialHovered = false;
    _isThirdDialHovered = false;
    _isYearDialCenterHovered = false;
    _isBranchDialCenterHovered = false;
    _isYunDialCenterHovered = false;
    _isShiDialCenterHovered = false;
    _hoveredClockRing = null;
    _clockTooltipPosition = null;
  }

  Widget _buildYearDial(DateTime time) {
    final startYear = ClockCalculations.yearCycleStart(time.year);
    final yearLabels = List<String>.generate(
      30,
      (index) => '${startYear + index}',
    );
    return MouseRegion(
      key: const ValueKey('fourth_small_dial'),
      onEnter: (_) => setState(_clearSmallDialHoverState),
      onExit: (_) => setState(_clearSmallDialHoverState),
      onHover: (event) {
        final index = dialIndexAt(event.localPosition, 30);
        final centerHovered = dialCenterHoveredAt(event.localPosition);
        if (index != _hoveredYearIndex ||
            centerHovered != _isYearDialCenterHovered) {
          setState(() {
            _clearSmallDialHoverState();
            _hoveredYearIndex = index;
            _isYearDialCenterHovered = centerHovered;
          });
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) {
          final index = dialIndexAt(details.localPosition, 30);
          setState(() {
            _clearSmallDialHoverState();
            if (index != null) {
              final selectedYear = startYear + index;
              _selectedYear = selectedYear;
              _now = _dateWithYear(_now, selectedYear);
            }
          });
        },
        child: SizedBox(
          width: _smallDialWidthVal,
          height: _smallDialHeightVal,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              SizedBox(
                width: _smallDialWidthVal,
                height: _smallDialWidthVal,
                child: CustomPaint(
                  painter: ThirtySegmentDialPainter(
                    time.year - startYear,
                    title: _shiLabel(time.year),
                    labels: yearLabels,
                    labelIndices: List<int>.generate(30, (index) => index),
                    startAtBottom: true,
                    rotateLabels: true,
                    titleFontSize: 19,
                    currentLabelOffsetY: 12,
                    hoveredIndex: _hoveredYearIndex,
                    centerHovered: _isYearDialCenterHovered,
                    hoverLabel: _hoveredYearIndex == null
                        ? null
                        : _yearLabel(startYear + _hoveredYearIndex!),
                    currentLabel: _yearLabel(time.year),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      color: _subtitleTextColor,
                      fontSize: _subtitleFontSizeVal,
                    ),
                    children: [
                      TextSpan(
                        text: _shiLabel(time.year),
                        style: TextStyle(fontWeight: _subtitleFontWeight),
                      ),
                      TextSpan(
                        text: _localized('（30年）', ' (30 years)', '（30年）'),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderBranchDial(DateTime time) {
    final huiIndex = ClockCalculations.huiIndex(time);
    final huiLabel = _huiLabel(time);
    return SizedBox(
      width: _smallDialWidthVal,
      height: _smallDialHeightVal,
      child: MouseRegion(
        key: const ValueKey('first_small_dial'),
        onEnter: (_) => setState(() {
          _clearSmallDialHoverState();
          _isFirstDialHovered = true;
        }),
        onExit: (_) => setState(_clearSmallDialHoverState),
        onHover: (event) {
          final index = dialIndexAt(event.localPosition, 12);
          final centerHovered = dialCenterHoveredAt(event.localPosition);
          if (index != _hoveredBranchIndex ||
              centerHovered != _isBranchDialCenterHovered) {
            setState(() {
              _clearSmallDialHoverState();
              _isFirstDialHovered = true;
              _hoveredBranchIndex = index;
              _isBranchDialCenterHovered = centerHovered;
            });
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final selectedHuiIndex = dialIndexAt(details.localPosition, 12);
            setState(() {
              _clearSmallDialHoverState();
              if (selectedHuiIndex != null) {
                final selectedHuiNumber =
                    ClockCalculations.huiNumber(time) +
                    selectedHuiIndex -
                    huiIndex;
                final selectedHuiYear = ClockCalculations.huiStartYear(
                  selectedHuiNumber,
                );
                _selectedYear = selectedHuiYear;
                _now = _dateWithYear(_now, selectedHuiYear);
              }
            });
          },
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              SizedBox(
                width: _smallDialWidthVal,
                height: _smallDialWidthVal,
                child: CustomPaint(
                  painter: BranchPlaceholderPainter(
                    _localized('日甲一元', 'Yuan 1', '日甲一元'),
                    huiIndex,
                    subtitle: huiLabel,
                    language: _language,
                    hoveredIndex: _hoveredBranchIndex,
                    centerHovered: _isBranchDialCenterHovered,
                    hoverLabel: _hoveredBranchIndex == null
                        ? null
                        : _huiLabelForNumber(
                            ClockCalculations.huiNumber(time) +
                                (_hoveredBranchIndex! - huiIndex),
                          ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(color: Color(0xFF37474F), fontSize: 12),
                    children: [
                      TextSpan(
                        text: _localized('日甲一元', 'Yuan 1', '日甲一元'),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(
                        text: _localized(
                          '（12会-129600年）',
                          ' (12 Hui - 129,600 years)',
                          '（12会・129,600年）',
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThirtySegmentDial(DateTime time) {
    final currentIndex = ClockCalculations.yunIndex(time);
    final huiLabel = _huiLabel(time);
    final firstYunNumber = ClockCalculations.yunNumber(time) - currentIndex;
    final yunLabel = _yunLabel(time.year);
    final hoverLabel = _hoveredYunIndex == null
        ? null
        : _yunLabelForNumber(firstYunNumber + _hoveredYunIndex!);
    return SizedBox(
      width: _smallDialWidthVal,
      height: _smallDialHeightVal,
      child: MouseRegion(
        key: const ValueKey('second_small_dial'),
        onEnter: (_) => setState(() {
          _clearSmallDialHoverState();
          _isSecondDialHovered = true;
        }),
        onExit: (_) => setState(_clearSmallDialHoverState),
        onHover: (event) {
          final index = dialIndexAt(event.localPosition, 30);
          final centerHovered = dialCenterHoveredAt(event.localPosition);
          if (index != _hoveredYunIndex ||
              centerHovered != _isYunDialCenterHovered) {
            setState(() {
              _clearSmallDialHoverState();
              _isSecondDialHovered = true;
              _hoveredYunIndex = index;
              _isYunDialCenterHovered = centerHovered;
            });
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final selectedIndex = dialIndexAt(details.localPosition, 30);
            setState(() {
              _clearSmallDialHoverState();
              if (selectedIndex != null) {
                final selectedYunNumber = firstYunNumber + selectedIndex;
                final selectedYunYear = ClockCalculations.yunStartYear(
                  selectedYunNumber,
                );
                _selectedYear = selectedYunYear;
                _now = _dateWithYear(_now, selectedYunYear);
              }
            });
          },
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              SizedBox(
                width: _smallDialWidthVal,
                height: _smallDialWidthVal,
                child: CustomPaint(
                  painter: ThirtySegmentDialPainter(
                    currentIndex,
                    title: huiLabel,
                    labels: List<String>.generate(
                      30,
                      (index) => '${firstYunNumber + index}',
                    ),
                    labelIndices: List<int>.generate(30, (index) => index),
                    startAtBottom: true,
                    hoveredIndex: _hoveredYunIndex,
                    centerHovered: _isYunDialCenterHovered,
                    hoverLabel: hoverLabel,
                    currentLabel: yunLabel,
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(color: Color(0xFF37474F), fontSize: 12),
                    children: [
                      TextSpan(
                        text: huiLabel,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(
                        text: _localized(
                          '（30运-10800年）',
                          ' (30 Yun - 10,800 years)',
                          '（30運・10,800年）',
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTwelveSegmentDial(int currentIndex, int year) {
    final startYear = ClockCalculations.yearCycleStart(year);
    return SizedBox(
      width: _smallDialWidthVal,
      height: _smallDialHeightVal,
      child: MouseRegion(
        key: const ValueKey('third_small_dial'),
        onEnter: (_) => setState(() {
          _clearSmallDialHoverState();
          _isThirdDialHovered = true;
        }),
        onExit: (_) => setState(_clearSmallDialHoverState),
        onHover: (event) {
          final index = dialIndexAt(event.localPosition, 12);
          final centerHovered = dialCenterHoveredAt(event.localPosition);
          if (index != _hoveredShiIndex ||
              centerHovered != _isShiDialCenterHovered) {
            setState(() {
              _clearSmallDialHoverState();
              _isThirdDialHovered = true;
              _hoveredShiIndex = index;
              _isShiDialCenterHovered = centerHovered;
            });
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final selectedShiIndex = dialIndexAt(details.localPosition, 12);
            setState(() {
              _clearSmallDialHoverState();
              if (selectedShiIndex != null) {
                final selectedShiYear = ClockCalculations.yearCycleStart(
                  year +
                      (selectedShiIndex - currentIndex) *
                          ClockCalculations.yearsPerShi,
                );
                _selectedYear = selectedShiYear;
                _now = _dateWithYear(_now, selectedShiYear);
              }
            });
          },
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              SizedBox(
                width: _smallDialWidthVal,
                height: _smallDialWidthVal,
                child: CustomPaint(
                  painter: TwelveSegmentDialPainter(
                    currentIndex,
                    startYear,
                    language: _language,
                    title: _yunLabel(year),
                    subtitle: _shiLabel(year),
                    hoveredIndex: _hoveredShiIndex,
                    centerHovered: _isShiDialCenterHovered,
                    hoverLabel: _hoveredShiIndex == null
                        ? null
                        : _shiLabel(
                            year +
                                (_hoveredShiIndex! - currentIndex) *
                                    ClockCalculations.yearsPerShi,
                          ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      color: Color(0xFF37474F),
                      fontSize: 12,
                    ),
                    children: [
                      TextSpan(
                        text: _yunLabel(year),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(
                        text: _localized(
                          '（12世-360年）',
                          ' (12 Shi - 360 years)',
                          '（12世・360年）',
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
