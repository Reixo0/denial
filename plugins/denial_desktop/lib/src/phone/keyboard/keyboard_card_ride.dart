import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'package:denial_flutter_sdk/rendering.dart' show WindowPose;

/// Where the shell draws each app while it moves the app itself: its recents
/// card, its flight home. As Android parents the IME to its app's surface
/// during the recents animation (DisplayContent.isImeAttachedToApp), the
/// keyboard draws through the same pose and goes wherever its app goes.
class WindowStandIns extends ChangeNotifier {
  WindowStandIns._();

  static final WindowStandIns instance = WindowStandIns._();

  final _poses = <int, List<ValueListenable<WindowPose>>>{};
  bool _notifyScheduled = false;

  /// The pose the app is drawn at now; the newest stand-in wins.
  ValueListenable<WindowPose>? of(int? objectId) =>
      objectId == null ? null : _poses[objectId]?.lastOrNull;

  void add(int objectId, ValueListenable<WindowPose> pose) {
    (_poses[objectId] ??= []).add(pose);
    _changed();
  }

  void remove(int objectId, ValueListenable<WindowPose> pose) {
    final list = _poses[objectId];
    if (list == null || !list.remove(pose)) return;
    if (list.isEmpty) _poses.remove(objectId);
    _changed();
  }

  // Stand-ins come and go while the tree builds or unmounts: listeners hear
  // of them once that frame's build is over.
  void _changed() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase != SchedulerPhase.persistentCallbacks &&
        phase != SchedulerPhase.midFrameMicrotasks) {
      notifyListeners();
      return;
    }
    if (_notifyScheduled) return;
    _notifyScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _notifyScheduled = false;
      notifyListeners();
    });
  }
}

/// The pose of [objectId]'s stand-in, or null while the app is drawn where
/// it is.
class StandInPose extends ChangeNotifier
    implements ValueListenable<WindowPose?> {
  StandInPose() {
    WindowStandIns.instance.addListener(_rebind);
  }

  int? _objectId;
  ValueListenable<WindowPose>? _pose;

  int? get objectId => _objectId;
  set objectId(int? value) {
    if (value == _objectId) return;
    _objectId = value;
    _rebind();
  }

  @override
  WindowPose? get value => _pose?.value;

  void _rebind() {
    final next = WindowStandIns.instance.of(_objectId);
    if (identical(next, _pose)) return;
    _pose?.removeListener(notifyListeners);
    _pose = next?..addListener(notifyListeners);
    notifyListeners();
  }

  @override
  void dispose() {
    WindowStandIns.instance.removeListener(_rebind);
    _pose?.removeListener(notifyListeners);
    super.dispose();
  }
}

/// Draws a full-screen child as it is, or, while [pose] has a value, the
/// way PosedWindow draws an app into that pose: scaled to cover it and
/// clipped to its rounded rectangle. Switching costs no rebuild.
class KeyboardCardRide extends SingleChildRenderObjectWidget {
  const KeyboardCardRide({super.key, required this.pose, super.child});

  final ValueListenable<WindowPose?> pose;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderKeyboardCardRide(pose);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderKeyboardCardRide).pose = pose;
  }
}

class _RenderKeyboardCardRide extends RenderProxyBox {
  _RenderKeyboardCardRide(this._pose);

  ValueListenable<WindowPose?> _pose;
  final _clip = LayerHandle<ClipRRectLayer>();
  final _transform = LayerHandle<TransformLayer>();
  final _opacity = LayerHandle<OpacityLayer>();

  set pose(ValueListenable<WindowPose?> value) {
    if (identical(value, _pose)) return;
    if (attached) {
      _pose.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _pose = value;
    markNeedsPaint();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _pose.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _pose.removeListener(markNeedsPaint);
    super.detach();
  }

  Matrix4 _matrixFor(Rect rect) {
    if (size.isEmpty) return Matrix4.identity();
    final sx = rect.width / size.width;
    final sy = rect.height / size.height;
    final scale = sx > sy ? sx : sy;
    return Matrix4.diagonal3Values(scale, scale, 1)..setTranslationRaw(
      rect.center.dx - size.width * scale / 2,
      rect.center.dy - size.height * scale / 2,
      0,
    );
  }

  void _dropLayers() {
    _clip.layer = null;
    _transform.layer = null;
    _opacity.layer = null;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final pose = _pose.value;
    if (child == null) return;
    if (pose == null) {
      _dropLayers();
      context.paintChild(child!, offset);
      return;
    }
    final alpha = (pose.opacity.clamp(0.0, 1.0) * 255).round();
    if (size.isEmpty || pose.rect.isEmpty || alpha == 0) {
      _dropLayers();
      return;
    }
    void posed(PaintingContext context, Offset offset) {
      final rect = pose.rect;
      _clip.layer = context.pushClipRRect(
        needsCompositing,
        offset,
        rect,
        RRect.fromRectAndRadius(rect, Radius.circular(pose.radius)),
        (context, offset) {
          _transform.layer = context.pushTransform(
            needsCompositing,
            offset,
            _matrixFor(rect),
            (context, offset) => context.paintChild(child!, offset),
            oldLayer: _transform.layer,
          );
        },
        oldLayer: _clip.layer,
      );
    }

    if (alpha == 255) {
      _opacity.layer = null;
      posed(context, offset);
    } else {
      _opacity.layer = context.pushOpacity(
        offset,
        alpha,
        (context, offset) => posed(context, offset),
        oldLayer: _opacity.layer,
      );
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final pose = _pose.value;
    if (pose != null) transform.multiply(_matrixFor(pose.rect));
  }

  // A keyboard riding its app's card is a picture: the card takes touches.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _pose.value == null && super.hitTestChildren(result, position: position);

  @override
  void dispose() {
    _dropLayers();
    super.dispose();
  }
}

/// Android keeps each window's keyboard: an app left with its keyboard up
/// has it up again when it comes back, and its recents card (the task
/// snapshot) shows it. The windows left with the keyboard up, each with a
/// picture of the keyboard as it was.
class KeyboardMemory extends ChangeNotifier {
  KeyboardMemory._();

  static final KeyboardMemory instance = KeyboardMemory._();

  /// How many apps keep a keyboard picture; the oldest goes first.
  static const int _capacity = 8;

  final _images = <int, ui.Image?>{};

  /// Takes a picture of the keyboard on screen, if one shows.
  ui.Image? Function()? capture;

  /// The app the live keyboard belongs to, set by the shell controller: it
  /// rides that app's card or flight while the shell moves the app.
  final owner = ValueNotifier<int?>(null);

  bool contains(int objectId) => _images.containsKey(objectId);

  int? _restored;

  /// The app just came back with its keyboard: it shows at once, as it
  /// was, instead of sliding in.
  void markRestored(int objectId) => _restored = objectId;

  bool takeRestored(int objectId) {
    if (_restored != objectId) return false;
    _restored = null;
    return true;
  }

  ui.Image? imageOf(int objectId) => _images[objectId];

  void remember(int objectId) {
    ui.Image? image;
    try {
      image = capture?.call();
    } catch (_) {
      image = null;
    }
    _images.remove(objectId)?.dispose();
    while (_images.length >= _capacity) {
      _images.remove(_images.keys.first)?.dispose();
    }
    _images[objectId] = image;
    notifyListeners();
  }

  /// The app is in front again: its keyboard is the live one.
  bool take(int objectId) {
    if (!_images.containsKey(objectId)) return false;
    _images.remove(objectId)?.dispose();
    notifyListeners();
    return true;
  }

  void forget(int objectId) => take(objectId);

  /// Drops the apps that have closed.
  void retainOnly(Iterable<int> open) {
    final keep = open.toSet();
    final gone = _images.keys.where((id) => !keep.contains(id)).toList();
    if (gone.isEmpty) return;
    for (final id in gone) {
      _images.remove(id)?.dispose();
    }
    notifyListeners();
  }
}

/// The keyboard an app was left with, drawn over its recents card as
/// Android's task snapshot shows it. Full-screen; the picture sits at the
/// bottom at the keyboard's size.
class KeyboardSnapshot extends StatefulWidget {
  const KeyboardSnapshot({
    super.key,
    required this.objectId,
    this.enabled = true,
  });

  final int objectId;
  final bool enabled;

  @override
  State<KeyboardSnapshot> createState() => _KeyboardSnapshotState();
}

class _KeyboardSnapshotState extends State<KeyboardSnapshot> {
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    KeyboardMemory.instance.addListener(_update);
    _update();
  }

  @override
  void didUpdateWidget(KeyboardSnapshot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.objectId != widget.objectId) _update();
  }

  void _update() {
    final source = KeyboardMemory.instance.imageOf(widget.objectId);
    if (source == null && _image == null) return;
    if (source != null && _image != null && _image!.isCloneOf(source)) return;
    final old = _image;
    _image = source?.clone();
    if (mounted) setState(() {});
    // The old picture may still be on screen until the next frame.
    if (old != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  @override
  void dispose() {
    KeyboardMemory.instance.removeListener(_update);
    final image = _image;
    _image = null;
    if (image != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) => image.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    if (image == null || !widget.enabled) return const SizedBox.shrink();
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        width: double.infinity,
        height: image.height / ratio,
        child: RawImage(image: image, fit: BoxFit.fill),
      ),
    );
  }
}
