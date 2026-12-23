import 'dart:collection';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../data/hebrew_curriculum.dart';

import '../services/app_state_controller.dart';

class DrawnPoint {
  final Offset point;
  final Color color;
  final double strokeWidth;

  const DrawnPoint({
    required this.point,
    required this.color,
    required this.strokeWidth,
  });
}

class LetterTracingBoard extends StatefulWidget {
  final HebrewLetter letter;
  final ScriptMode scriptMode;
  final VoidCallback onSpeakLetter;
  final VoidCallback onCompletedTrace;
  final double bravoFillThreshold;
  final int defaultDrawColorIndex;

  const LetterTracingBoard({
    super.key,
    required this.letter,
    required this.scriptMode,
    required this.onSpeakLetter,
    required this.onCompletedTrace,
    this.bravoFillThreshold = 0.85,
    this.defaultDrawColorIndex = 3,
  });

  @override
  State<LetterTracingBoard> createState() => _LetterTracingBoardState();
}

class _LetterTracingBoardState extends State<LetterTracingBoard>
    with SingleTickerProviderStateMixin {
  static const int _gridSize = 80;
  static const int _tileDivisions = 10; // 10x10 spatial zones (8x8 cells each)

  static const List<Color> _crayonColors = kDrawingCrayonColors;

  final List<List<DrawnPoint>> _strokes = [];
  List<DrawnPoint>? _activeStroke;

  late int _selectedColorIndex;
  late bool _rainbowMode;
  double _rainbowHue = 0;
  bool _showGuide = true;

  Size _lastBoardSize = Size.zero;
  Set<int> _glyphMaskCells = <int>{};
  List<Set<int>> _components = const [];
  List<Set<int>> _checkpoints = const [];
  double _minRequiredStrokeLength = 40.0;

  final Set<int> _coveredCells = <int>{};
  double _drawnLength = 0.0;
  double _rawOverallFill = 0.0;
  double _coverage = 0.0;
  bool _readyToCelebrate = false;
  bool _celebratedThisRound = false;

  late final AnimationController _confettiController;

  void _applyDefaultColorFromSettings() {
    if (widget.defaultDrawColorIndex == kRainbowDrawColorIndex) {
      _rainbowMode = true;
      _selectedColorIndex = 3;
    } else {
      _rainbowMode = false;
      _selectedColorIndex = widget.defaultDrawColorIndex.clamp(
        0,
        _crayonColors.length - 1,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _applyDefaultColorFromSettings();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void didUpdateWidget(covariant LetterTracingBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.defaultDrawColorIndex != widget.defaultDrawColorIndex) {
      setState(_applyDefaultColorFromSettings);
    }
    if (oldWidget.letter.id != widget.letter.id ||
        oldWidget.scriptMode != widget.scriptMode) {
      _clearBoard(rebuildMask: true);
    } else if (oldWidget.bravoFillThreshold != widget.bravoFillThreshold) {
      setState(() {
        _evaluateCompletion(fingerLifted: _activeStroke == null);
      });
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  double _brushWidthForBoard(Size size) {
    if (size.width <= 0 || size.height <= 0) return 26.0;
    final shortest = min(size.width, size.height);
    return (shortest * 0.082).clamp(22.0, 38.0);
  }

  void _clearBoard({bool rebuildMask = false}) {
    setState(() {
      _strokes.clear();
      _activeStroke = null;
      _coveredCells.clear();
      _drawnLength = 0.0;
      _rawOverallFill = 0.0;
      _coverage = 0.0;
      _readyToCelebrate = false;
      _celebratedThisRound = false;
      if (rebuildMask) {
        _glyphMaskCells = <int>{};
        _components = const [];
        _checkpoints = const [];
      }
    });
    if (rebuildMask && _lastBoardSize != Size.zero) {
      _computeGlyphMask(_lastBoardSize);
    }
  }

  void _undoStroke() {
    if (_strokes.isEmpty) return;
    setState(() {
      _strokes.removeLast();
      _recalculateCoverageFromStrokes();
    });
  }

  Color _nextPointColor() {
    if (_rainbowMode) {
      _rainbowHue = (_rainbowHue + 7) % 360;
      return HSVColor.fromAHSV(1.0, _rainbowHue, 0.88, 0.95).toColor();
    }
    return _crayonColors[_selectedColorIndex];
  }

  Future<void> _computeGlyphMask(Size boardSize) async {
    if (boardSize.width <= 10 || boardSize.height <= 10) return;
    final expectedLetter = widget.letter.letter;
    final expectedMode = widget.scriptMode;

    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, _gridSize.toDouble(), _gridSize.toDouble()),
      );
      canvas.scale(
        _gridSize / boardSize.width,
        _gridSize / boardSize.height,
      );

      _paintGuideGlyph(
        canvas: canvas,
        size: boardSize,
        letter: expectedLetter,
        scriptMode: expectedMode,
        color: const Color(0xFFFFFFFF),
      );

      final picture = recorder.endRecording();
      final img = await picture.toImage(_gridSize, _gridSize);
      final byteData =
          await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      img.dispose();

      if (!mounted ||
          byteData == null ||
          widget.letter.letter != expectedLetter ||
          widget.scriptMode != expectedMode) {
        return;
      }

      final bytes = byteData.buffer.asUint8List();
      final Set<int> mask = <int>{};
      int minX = _gridSize, maxX = 0, minY = _gridSize, maxY = 0;

      for (int y = 0; y < _gridSize; y++) {
        for (int x = 0; x < _gridSize; x++) {
          final alpha = bytes[(y * _gridSize + x) * 4 + 3];
          // Use solid glyph interior threshold so anti-aliased fringe is ignored
          if (alpha >= 115) {
            mask.add(y * _gridSize + x);
            if (x < minX) minX = x;
            if (x > maxX) maxX = x;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
          }
        }
      }

      if (mask.isNotEmpty) {
        final components = _extractConnectedComponents(mask);
        final checkpoints = _extractSpatialCheckpoints(mask);
        final spanX = ((maxX - minX + 1) / _gridSize) * boardSize.width;
        final spanY = ((maxY - minY + 1) / _gridSize) * boardSize.height;
        final minStrokeLen = max(36.0, max(spanX, spanY) * 0.72);

        setState(() {
          _glyphMaskCells = mask;
          _components = components;
          _checkpoints = checkpoints;
          _minRequiredStrokeLength = minStrokeLen;
          _recalculateCoverageFromStrokes();
        });
      }
    } catch (_) {
      // Headless widget tests without rasterizer keep empty mask safely.
    }
  }

  /// Finds disconnected strokes of multi-part Hebrew letters (e.g., ה, ק, cursive א)
  /// so every detached part must be filled before Bravo triggers.
  static List<Set<int>> _extractConnectedComponents(Set<int> mask) {
    final visited = <int>{};
    final rawComponents = <Set<int>>[];

    for (final start in mask) {
      if (visited.contains(start)) continue;
      final comp = <int>{};
      final queue = Queue<int>()..add(start);
      visited.add(start);

      while (queue.isNotEmpty) {
        final cell = queue.removeFirst();
        comp.add(cell);
        final cx = cell % _gridSize;
        final cy = cell ~/ _gridSize;
        for (int dy = -1; dy <= 1; dy++) {
          for (int dx = -1; dx <= 1; dx++) {
            if (dx == 0 && dy == 0) continue;
            final nx = cx + dx;
            final ny = cy + dy;
            if (nx >= 0 && nx < _gridSize && ny >= 0 && ny < _gridSize) {
              final neighbor = ny * _gridSize + nx;
              if (mask.contains(neighbor) && visited.add(neighbor)) {
                queue.add(neighbor);
              }
            }
          }
        }
      }
      if (comp.length >= 6) {
        rawComponents.add(comp);
      }
    }
    return rawComponents.isEmpty ? [mask] : rawComponents;
  }

  /// Partitions the glyph mask into 10x10 spatial checkpoint zones so every
  /// branch, leg, prong, and extremity of a letter (e.g. arms/legs of א,
  /// 3 prongs of ש, bottom tip of ו/ך/ן) must be painted.
  static List<Set<int>> _extractSpatialCheckpoints(Set<int> mask) {
    const int tileStep = _gridSize ~/ _tileDivisions; // 8 cells
    final Map<int, Set<int>> buckets = {};

    for (final cell in mask) {
      final x = cell % _gridSize;
      final y = cell ~/ _gridSize;
      final tx = (x ~/ tileStep).clamp(0, _tileDivisions - 1);
      final ty = (y ~/ tileStep).clamp(0, _tileDivisions - 1);
      final key = ty * _tileDivisions + tx;
      (buckets[key] ??= <int>{}).add(cell);
    }

    if (buckets.isEmpty) return [mask];
    int largestTile = 0;
    for (final b in buckets.values) {
      if (b.length > largestTile) largestTile = b.length;
    }
    // Keep tiles that hold a meaningful piece of a stroke/tip, ignoring 1-4px grazing edges
    final minCellsForCheckpoint = max(8, (largestTile * 0.22).round());
    final filtered = buckets.values
        .where((b) => b.length >= minCellsForCheckpoint)
        .toList();
    return filtered.isEmpty ? buckets.values.toList() : filtered;
  }

  void _stampPointOnGrid(Offset localPos, Size boardSize, double brushWidth) {
    if (_glyphMaskCells.isEmpty ||
        boardSize.width <= 0 ||
        boardSize.height <= 0) {
      return;
    }
    final gx = (localPos.dx / boardSize.width) * _gridSize;
    final gy = (localPos.dy / boardSize.height) * _gridSize;
    // Exact 1:1 visual brush radius (brushWidth / 2) — no artificial inflation!
    final rx = ((brushWidth * 0.50) / boardSize.width) * _gridSize;
    final ry = ((brushWidth * 0.50) / boardSize.height) * _gridSize;
    if (rx <= 0 || ry <= 0) return;

    final minX = max(0, (gx - rx).floor());
    final maxX = min(_gridSize - 1, (gx + rx).ceil());
    final minY = max(0, (gy - ry).floor());
    final maxY = min(_gridSize - 1, (gy + ry).ceil());

    for (int y = minY; y <= maxY; y++) {
      for (int x = minX; x <= maxX; x++) {
        final dx = (x + 0.5 - gx) / rx;
        final dy = (y + 0.5 - gy) / ry;
        if (dx * dx + dy * dy <= 1.0) {
          final cell = y * _gridSize + x;
          if (_glyphMaskCells.contains(cell)) {
            _coveredCells.add(cell);
          }
        }
      }
    }
  }

  void _stampSegmentOnGrid(
    Offset a,
    Offset b,
    Size boardSize,
    double brushWidth,
  ) {
    final dist = (b - a).distance;
    _drawnLength += dist;
    final steps = max(1, (dist / 4.0).ceil());
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      _stampPointOnGrid(Offset.lerp(a, b, t)!, boardSize, brushWidth);
    }
  }

  void _recalculateCoverageFromStrokes() {
    _coveredCells.clear();
    _drawnLength = 0.0;
    if (_glyphMaskCells.isEmpty || _lastBoardSize == Size.zero) {
      _coverage = 0.0;
      _readyToCelebrate = false;
      return;
    }
    for (final stroke in _strokes) {
      for (int i = 0; i < stroke.length; i++) {
        if (i == 0) {
          _stampPointOnGrid(
            stroke[i].point,
            _lastBoardSize,
            stroke[i].strokeWidth,
          );
        } else {
          _stampSegmentOnGrid(
            stroke[i - 1].point,
            stroke[i].point,
            _lastBoardSize,
            stroke[i].strokeWidth,
          );
        }
      }
    }
    _evaluateCompletion(fingerLifted: _activeStroke == null);
  }

  void _evaluateCompletion({required bool fingerLifted}) {
    if (_glyphMaskCells.isEmpty) {
      _rawOverallFill = 0.0;
      _coverage = 0.0;
      _readyToCelebrate = false;
      return;
    }

    final minOverallFill = widget.bravoFillThreshold.clamp(0.20, 0.95);

    // 1. Primary metric: Overall visual glyph pixel fill
    final overallFill = _coveredCells.length / _glyphMaskCells.length;
    _rawOverallFill = overallFill;
    final overallProgress = (overallFill / minOverallFill).clamp(0.0, 1.0);

    // 2. Proportional stroke travel length check (prevents accidental single dot tap)
    final requiredLen =
        _minRequiredStrokeLength * (minOverallFill / 0.85).clamp(0.25, 1.05);
    final double lengthProgress =
        (_drawnLength / requiredLen).clamp(0.0, 1.0);

    // 3. Only enforce strict multi-component & all-branch checkpoints at high settings (>= 80%)
    bool allComponentsFilled = true;
    double lowestCompProgress = 1.0;
    bool checkpointsSatisfied = true;
    double checkpointProgress = 1.0;

    if (minOverallFill >= 0.80) {
      final minComponentFill = (minOverallFill - 0.08).clamp(0.65, 0.86);
      for (final comp in _components) {
        int hit = 0;
        for (final c in comp) {
          if (_coveredCells.contains(c)) hit++;
        }
        final ratio = hit / comp.length;
        if (ratio < minComponentFill) {
          allComponentsFilled = false;
        }
        final prog = (ratio / minComponentFill).clamp(0.0, 1.0);
        if (prog < lowestCompProgress) lowestCompProgress = prog;
      }

      if (_checkpoints.isNotEmpty) {
        final minCheckpointFill = (minOverallFill - 0.20).clamp(0.55, 0.74);
        int passedCheckpoints = 0;
        for (final cp in _checkpoints) {
          int hit = 0;
          for (final c in cp) {
            if (_coveredCells.contains(c)) hit++;
          }
          if ((hit / cp.length) >= minCheckpointFill) {
            passedCheckpoints++;
          }
        }
        final requiredCpRatio = minOverallFill >= 0.85 ? 1.0 : 0.88;
        final actualCpRatio = passedCheckpoints / _checkpoints.length;
        checkpointsSatisfied = actualCpRatio >= requiredCpRatio;
        checkpointProgress = (actualCpRatio / requiredCpRatio).clamp(0.0, 1.0);
      }
    }

    final bool allCriteriaMet = overallFill >= minOverallFill &&
        allComponentsFilled &&
        checkpointsSatisfied &&
        _drawnLength >= requiredLen;

    _readyToCelebrate = allCriteriaMet;

    final rawProgress = min(
      min(overallProgress, lowestCompProgress),
      min(checkpointProgress, lengthProgress),
    );
    _coverage = allCriteriaMet ? 1.0 : min(0.95, rawProgress);

    // Only trigger Bravo celebration AFTER the child lifts their finger!
    if (fingerLifted && !_celebratedThisRound && _readyToCelebrate) {
      _triggerCelebration();
    }
  }

  void _triggerCelebration() {
    _celebratedThisRound = true;
    _confettiController.forward(from: 0.0);
    widget.onCompletedTrace();
  }

  static void _paintGuideGlyph({
    required Canvas canvas,
    required Size size,
    required String letter,
    required ScriptMode scriptMode,
    required Color color,
  }) {
    final shortest = min(size.width, size.height);
    final fontSize = shortest * 0.68;
    final tp = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontFamily: scriptMode.fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
          height: 1.05,
          color: color,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();

    final offset = Offset(
      (size.width - tp.width) / 2,
      (size.height - tp.height) / 2,
    );
    tp.paint(canvas, offset);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Drawing Canvas Card
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _celebratedThisRound
                    ? const Color(0xFFFFB300)
                    : widget.letter.accentColor.withValues(alpha: 0.45),
                width: 3.5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x16000000),
                  blurRadius: 12,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final boardSize = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  final brushWidth = _brushWidthForBoard(boardSize);

                  if (boardSize != _lastBoardSize &&
                      boardSize.width > 10 &&
                      boardSize.height > 10) {
                    _lastBoardSize = boardSize;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) _computeGlyphMask(boardSize);
                    });
                  }

                  return Stack(
                    children: [
                      // Finger Drawing Surface (non-scrollable)
                      Positioned.fill(
                        child: GestureDetector(
                          key: const Key('tracing_canvas_detector'),
                          behavior: HitTestBehavior.opaque,
                          onPanStart: (details) {
                            final pt = DrawnPoint(
                              point: details.localPosition,
                              color: _nextPointColor(),
                              strokeWidth: brushWidth,
                            );
                            setState(() {
                              _activeStroke = [pt];
                              _strokes.add(_activeStroke!);
                              _stampPointOnGrid(
                                pt.point,
                                boardSize,
                                brushWidth,
                              );
                              _evaluateCompletion(fingerLifted: false);
                            });
                          },
                          onPanUpdate: (details) {
                            if (_activeStroke == null) return;
                            final prev = _activeStroke!.last.point;
                            final pt = DrawnPoint(
                              point: details.localPosition,
                              color: _nextPointColor(),
                              strokeWidth: brushWidth,
                            );
                            setState(() {
                              _activeStroke!.add(pt);
                              _stampSegmentOnGrid(
                                prev,
                                pt.point,
                                boardSize,
                                brushWidth,
                              );
                              _evaluateCompletion(fingerLifted: false);
                            });
                          },
                          onPanEnd: (_) {
                            setState(() {
                              _activeStroke = null;
                              _evaluateCompletion(fingerLifted: true);
                            });
                          },
                          onPanCancel: () {
                            setState(() {
                              _activeStroke = null;
                              _evaluateCompletion(fingerLifted: true);
                            });
                          },
                          child: CustomPaint(
                            painter: _TracingBoardPainter(
                              letter: widget.letter.letter,
                              scriptMode: widget.scriptMode,
                              accentColor: widget.letter.accentColor,
                              showGuide: _showGuide,
                              strokes: _strokes,
                            ),
                          ),
                        ),
                      ),

                      // Top-Right Instruction & Progress Pill
                      Positioned(
                        top: 10,
                        right: 12,
                        child: IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _celebratedThisRound
                                  ? const Color(0xFFFFF8E1)
                                  : const Color(0xFFF5F7FA),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _celebratedThisRound
                                    ? const Color(0xFFFFB300)
                                    : const Color(0xFFE0E6ED),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _celebratedThisRound
                                      ? Icons.auto_awesome_rounded
                                      : Icons.edit_rounded,
                                  size: 18,
                                  color: _celebratedThisRound
                                      ? const Color(0xFFFF8F00)
                                      : widget.letter.accentColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _celebratedThisRound
                                      ? 'כָּל הַכָּבוֹד! ⭐'
                                      : 'מִלּוּי: ${(_rawOverallFill * 100).round()}% / ${(widget.bravoFillThreshold * 100).round()}%',
                                  style: TextStyle(
                                    fontFamily: 'HebrewPrint',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    color: _celebratedThisRound
                                        ? const Color(0xFFE65100)
                                        : const Color(0xFF455A64),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 48,
                                  height: 8,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: _coverage,
                                      backgroundColor:
                                          const Color(0xFFE0E0E0),
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                            _celebratedThisRound
                                                ? const Color(0xFFFFB300)
                                                : widget.letter.accentColor,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Top-Left Floating Controls (Speak Aloud & Show/Hide Guide)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _BoardIconButton(
                              tooltip: 'הַצֵּג אוֹת לְעֶזְרָה',
                              icon: _showGuide
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                              backgroundColor: _showGuide
                                  ? const Color(0xFFEDE7F6)
                                  : const Color(0xFFECEFF1),
                              iconColor: _showGuide
                                  ? const Color(0xFF5E35B1)
                                  : const Color(0xFF78909C),
                              onTap: () {
                                setState(() => _showGuide = !_showGuide);
                              },
                            ),
                            const SizedBox(width: 8),
                            _BoardIconButton(
                              tooltip: 'הַקְשֵׁב לָאוֹת',
                              icon: Icons.volume_up_rounded,
                              backgroundColor: widget.letter.accentColor,
                              iconColor: Colors.white,
                              size: 46,
                              onTap: widget.onSpeakLetter,
                            ),
                          ],
                        ),
                      ),

                      // Confetti Star Burst Overlay
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _confettiController,
                            builder: (context, _) {
                              if (!_confettiController.isAnimating &&
                                  _confettiController.value == 0) {
                                return const SizedBox.shrink();
                              }
                              return CustomPaint(
                                painter: _ConfettiStarsPainter(
                                  progress: _confettiController.value,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Child-friendly Crayon Palette + Undo + Clear Broom
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Color crayons
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (int i = 0; i < _crayonColors.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _rainbowMode = false;
                                _selectedColorIndex = i;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width:
                                  (!_rainbowMode && _selectedColorIndex == i)
                                      ? 30
                                      : 24,
                              height:
                                  (!_rainbowMode && _selectedColorIndex == i)
                                      ? 30
                                      : 24,
                              decoration: BoxDecoration(
                                color: _crayonColors[i],
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: (!_rainbowMode &&
                                          _selectedColorIndex == i)
                                      ? const Color(0xFF263238)
                                      : Colors.white,
                                  width: (!_rainbowMode &&
                                          _selectedColorIndex == i)
                                      ? 3
                                      : 2,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x22000000),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      // Rainbow Magic Brush
                      GestureDetector(
                        onTap: () {
                          setState(() => _rainbowMode = true);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: _rainbowMode ? 32 : 26,
                          height: _rainbowMode ? 32 : 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const SweepGradient(
                              colors: [
                                Colors.red,
                                Colors.orange,
                                Colors.yellow,
                                Colors.green,
                                Colors.blue,
                                Colors.purple,
                                Colors.red,
                              ],
                            ),
                            border: Border.all(
                              color: _rainbowMode
                                  ? const Color(0xFF263238)
                                  : Colors.white,
                              width: _rainbowMode ? 3 : 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.auto_fix_high_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // Undo button
              TextButton.icon(
                onPressed: _strokes.isEmpty ? null : _undoStroke,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.undo_rounded, size: 20),
                label: const Text(
                  'בַּטֵּל',
                  style: TextStyle(
                    fontFamily: 'HebrewPrint',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),

              const SizedBox(width: 4),

              // Clear button
              FilledButton.tonalIcon(
                onPressed: () => _clearBoard(rebuildMask: false),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFFEBEE),
                  foregroundColor: const Color(0xFFC62828),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.cleaning_services_rounded, size: 18),
                label: const Text(
                  'נַקֵּה',
                  style: TextStyle(
                    fontFamily: 'HebrewPrint',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BoardIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;
  final double size;

  const _BoardIconButton({
    required this.tooltip,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: iconColor, size: size * 0.54),
          ),
        ),
      ),
    );
  }
}

class _TracingBoardPainter extends CustomPainter {
  final String letter;
  final ScriptMode scriptMode;
  final Color accentColor;
  final bool showGuide;
  final List<List<DrawnPoint>> strokes;

  _TracingBoardPainter({
    required this.letter,
    required this.scriptMode,
    required this.accentColor,
    required this.showGuide,
    required this.strokes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Soft notebook ruled guide lines
    final linePaint = Paint()
      ..color = const Color(0xFFE3F2FD)
      ..strokeWidth = 1.5;

    final topRule = size.height * 0.20;
    final midRule = size.height * 0.50;
    final bottomRule = size.height * 0.80;

    canvas.drawLine(
      Offset(18, topRule),
      Offset(size.width - 18, topRule),
      linePaint,
    );
    canvas.drawLine(
      Offset(18, bottomRule),
      Offset(size.width - 18, bottomRule),
      linePaint,
    );

    final dashPaint = Paint()
      ..color = const Color(0xFFBBDEFB)
      ..strokeWidth = 1.2;
    for (double x = 18; x < size.width - 24; x += 14) {
      canvas.drawLine(Offset(x, midRule), Offset(x + 7, midRule), dashPaint);
    }

    // Faded guide letter in center for finger tracing
    if (showGuide) {
      _LetterTracingBoardState._paintGuideGlyph(
        canvas: canvas,
        size: size,
        letter: letter,
        scriptMode: scriptMode,
        color: accentColor.withValues(alpha: 0.23),
      );
    }

    // Child's drawn strokes
    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        final p = stroke.first;
        final dotPaint = Paint()
          ..color = p.color
          ..style = PaintingStyle.fill;
        canvas.drawCircle(p.point, p.strokeWidth / 2, dotPaint);
      } else {
        for (int i = 1; i < stroke.length; i++) {
          final prev = stroke[i - 1];
          final curr = stroke[i];
          final segPaint = Paint()
            ..color = curr.color
            ..strokeWidth = curr.strokeWidth
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke;
          canvas.drawLine(prev.point, curr.point, segPaint);
        }
      }
    }

    // Faint ghost overlay of the letter boundary on top of strokes so the child
    // can still see any unfilled branches/edges clearly while coloring!
    if (showGuide && strokes.isNotEmpty) {
      _LetterTracingBoardState._paintGuideGlyph(
        canvas: canvas,
        size: size,
        letter: letter,
        scriptMode: scriptMode,
        color: accentColor.withValues(alpha: 0.08),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TracingBoardPainter oldDelegate) => true;
}

class _ConfettiStarsPainter extends CustomPainter {
  final double progress;

  _ConfettiStarsPainter({required this.progress});

  static const List<Color> _starColors = [
    Color(0xFFFFB300),
    Color(0xFFE53935),
    Color(0xFF43A047),
    Color(0xFF1E88E5),
    Color(0xFFD81B60),
    Color(0xFF8E24AA),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) * 0.52;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    for (int i = 0; i < 18; i++) {
      final angle = (i / 18.0) * 2 * pi + progress * 0.8;
      final ring =
          (i.isEven ? 1.0 : 0.68) *
          maxRadius *
          Curves.easeOut.transform(progress);
      final pos = center + Offset(cos(angle) * ring, sin(angle) * ring);
      final paint = Paint()
        ..color = _starColors[i % _starColors.length].withValues(alpha: opacity)
        ..style = PaintingStyle.fill;
      _drawStar(canvas, pos, i.isEven ? 14 : 10, paint);
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = (i * pi / 5) - pi / 2;
      final pt = Offset(c.dx + cos(a) * rad, c.dy + sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ConfettiStarsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
