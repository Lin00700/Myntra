import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

const _poster = 'assets/wallpapers/kyuu_sea.jpg';
const _loop = 'assets/wallpapers/kyuu_sea.mp4';
const _loopSize = Size(1920, 1080);
const _reveal = Duration(milliseconds: 250);
const _fadeIn = Duration(milliseconds: 600);

/// KYUU's sea from kyuu.me behind the panel desktop: its first frame at once
/// on every platform, and the loop over it where the platform player plays it. The
/// loop stops while nothing sees it (the app in the background, the desktop
/// covered or motion turned down) and never keeps the display awake.
class PanelWallpaper extends StatefulWidget {
  const PanelWallpaper({super.key});

  @override
  State<PanelWallpaper> createState() => _PanelWallpaperState();
}

class _PanelWallpaperState extends State<PanelWallpaper>
    with WidgetsBindingObserver {
  /// The plugin forgets every player of an earlier run once per process.
  static Future<void>? _platformReady;

  int? _player;
  StreamSubscription<VideoEvent>? _events;
  Timer? _revealTimer;
  var _initialized = false;
  var _playing = false;
  var _shown = false;
  var _visible = true;
  var _still = false;
  var _resumed = true;
  var _size = _loopSize;

  static bool get _plays =>
      (system.isMacOS || system.isWindows) &&
      !Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _resumed = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (_plays) {
      unawaited(_start());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.valuesOf(context).enabled;
    _still = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _revealTimer?.cancel();
    unawaited(_events?.cancel());
    final player = _player;
    if (player != null) {
      unawaited(_quietly(VideoPlayerPlatform.instance.dispose(player)));
    }
    super.dispose();
  }

  Future<void> _start() async {
    final platform = VideoPlayerPlatform.instance;
    try {
      await (_platformReady ??= platform.init());
      final player = await platform.createWithOptions(
        VideoCreationOptions(
          dataSource: DataSource(
            sourceType: DataSourceType.asset,
            asset: _loop,
          ),
          viewType: VideoViewType.textureView,
        ),
      );
      if (player == null) {
        return;
      }
      if (!mounted) {
        unawaited(_quietly(platform.dispose(player)));
        return;
      }
      _events = platform
          .videoEventsFor(player)
          .listen(_onEvent, onError: (Object _) {});
      setState(() => _player = player);
      await platform.setLooping(player, true);
      await platform.setVolume(player, 0);
      await platform.setPreventsDisplaySleepDuringVideoPlayback(player, false);
    } on Object catch (error) {
      commonPrint.log('wallpaper loop unavailable: $error');
    }
  }

  void _onEvent(VideoEvent event) {
    if (event.eventType != VideoEventType.initialized || !mounted) {
      return;
    }
    final size = event.size;
    _initialized = true;
    if (size != null && !size.isEmpty) {
      setState(() => _size = size);
    }
    _sync();
  }

  void _sync() {
    final player = _player;
    if (player == null || !_initialized) {
      return;
    }
    final play = _visible && !_still && _resumed;
    if (play == _playing) {
      return;
    }
    _playing = play;
    final platform = VideoPlayerPlatform.instance;
    unawaited(_quietly(play ? platform.play(player) : platform.pause(player)));
    if (play && !_shown) {
      _revealTimer ??= Timer(_reveal, () {
        if (mounted) {
          setState(() => _shown = true);
        }
      });
    }
  }

  Future<void> _quietly(Future<void> call) =>
      call.catchError((Object error) => commonPrint.log('wallpaper: $error'));

  @override
  Widget build(BuildContext context) {
    final player = _player;
    final dark = context.colorScheme.brightness == Brightness.dark;
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Image(
            image: AssetImage(_poster),
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
          if (player != null)
            AnimatedOpacity(
              opacity: _shown ? 1 : 0,
              duration: _fadeIn,
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox.fromSize(
                  size: _size,
                  child: VideoPlayerPlatform.instance.buildViewWithOptions(
                    VideoViewOptions(playerId: player),
                  ),
                ),
              ),
            ),
          if (dark) const ColoredBox(color: Color(0x38000000)),
        ],
      ),
    );
  }
}
