import 'dart:async';
import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class StepVideoPlayer extends StatefulWidget {
  const StepVideoPlayer({super.key, required this.file, this.autoPlay = true});

  static const List<double> supportedPlaybackSpeeds = [
    0.25,
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    1.75,
    2.0,
  ];

  static const List<double> quickSlowMoSpeeds = [0.25, 0.5, 0.75, 1.0, 1.5];

  final File file;
  final bool autoPlay;

  @override
  State<StepVideoPlayer> createState() => _StepVideoPlayerState();
}

class _StepVideoPlayerState extends State<StepVideoPlayer> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  int _initRequestId = 0;
  int _speedRequestId = 0;
  bool _isLoading = true;
  bool _fileMissing = false;
  bool _wasPlaying = false;
  bool _isApplyingSpeed = false;
  String? _errorMessage;
  double _currentSpeed = 1.0;
  double _desiredSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _initializePlayer(resetState: false);
  }

  @override
  void didUpdateWidget(covariant StepVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.file.path != widget.file.path) {
      _disposeControllers();
      _initializePlayer();
    }
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    _initRequestId++;
    final videoController = _videoController;
    final chewieController = _chewieController;
    _videoController = null;
    _chewieController = null;
    videoController?.removeListener(_onVideoValueChanged);
    // Dispose Chewie before VideoPlayerController so listeners detach safely.
    chewieController?.dispose();
    videoController?.dispose();
  }

  void _onVideoValueChanged() {
    final controller = _videoController;
    if (controller == null || !mounted) return;
    final value = controller.value;
    final isPlaying = value.isPlaying;
    final startedPlaying = isPlaying && !_wasPlaying;
    _wasPlaying = isPlaying;

    // On iOS AVPlayer, calling setPlaybackSpeed before playback settles can
    // be ignored until play transitions to active; re-apply desired speed.
    if (startedPlaying &&
        Platform.isIOS &&
        (_desiredSpeed - 1.0).abs() > 0.01 &&
        (value.playbackSpeed - _desiredSpeed).abs() > 0.01) {
      unawaited(_applySpeedWithIosWorkaround(controller, _desiredSpeed));
      return;
    }

    if (_isApplyingSpeed) return;

    final speed = value.playbackSpeed;
    if ((speed - _currentSpeed).abs() > 0.01) {
      _desiredSpeed = speed;
      setState(() => _currentSpeed = speed);
    }
  }

  Future<void> _initializePlayer({bool resetState = true}) async {
    final requestId = ++_initRequestId;
    if (resetState) {
      setState(() {
        _isLoading = true;
        _fileMissing = false;
        _errorMessage = null;
        _currentSpeed = 1.0;
        _desiredSpeed = 1.0;
        _wasPlaying = false;
      });
    }

    final file = widget.file;
    bool exists = false;
    try {
      exists = await file.exists();
    } catch (_) {
      exists = false;
    }

    if (!mounted || requestId != _initRequestId) return;
    if (!exists) {
      setState(() {
        _isLoading = false;
        _fileMissing = true;
      });
      return;
    }

    final videoController = VideoPlayerController.file(file);
    try {
      await videoController.initialize();
      if (!mounted || requestId != _initRequestId) {
        await videoController.dispose();
        return;
      }

      final colorScheme = Theme.of(context).colorScheme;
      final ratio = videoController.value.aspectRatio;
      final chewieController = ChewieController(
        videoPlayerController: videoController,
        aspectRatio: ratio > 0 ? ratio : 16 / 9,
        autoPlay: widget.autoPlay,
        looping: false,
        allowFullScreen: true,
        allowPlaybackSpeedChanging: true,
        playbackSpeeds: StepVideoPlayer.supportedPlaybackSpeeds,
        materialProgressColors: ChewieProgressColors(
          playedColor: colorScheme.primary,
          handleColor: colorScheme.primary,
          bufferedColor: colorScheme.primary.withValues(alpha: 0.35),
          backgroundColor: colorScheme.surfaceContainerHighest,
        ),
        errorBuilder: (context, _) => const _VideoErrorView(
          icon: Icons.error_outline,
          message: 'Nie udało się odtworzyć wideo',
        ),
      );

      videoController.addListener(_onVideoValueChanged);

      setState(() {
        _videoController = videoController;
        _chewieController = chewieController;
        _currentSpeed = videoController.value.playbackSpeed;
        _isLoading = false;
      });
    } catch (_) {
      await videoController.dispose();
      if (!mounted || requestId != _initRequestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Nie udało się otworzyć pliku wideo.';
      });
    }
  }

  Future<void> _setSpeed(double speed) async {
    final controller = _videoController;
    if (controller == null) return;
    final previousSpeed = _desiredSpeed;
    _desiredSpeed = speed;
    if (mounted) {
      setState(() => _currentSpeed = speed);
    }
    await _applySpeedWithIosWorkaround(
      controller,
      speed,
      previousSpeed: previousSpeed,
    );
  }

  Future<void> _applySpeedWithIosWorkaround(
    VideoPlayerController controller,
    double speed, {
    double? previousSpeed,
  }) async {
    final requestId = ++_speedRequestId;
    final prev = previousSpeed ?? controller.value.playbackSpeed;
    _isApplyingSpeed = true;

    try {
      // On iOS AVPlayer, jumping straight from >= 1.0x to <= 0.5x on first tap
      // can silently stay at 1.0x until primed through an intermediate rate.
      if (Platform.isIOS && prev >= 0.99 && speed <= 0.5) {
        await controller.setPlaybackSpeed(0.75);
        await Future<void>.delayed(const Duration(milliseconds: 60));
        if (!mounted ||
            requestId != _speedRequestId ||
            controller != _videoController) {
          return;
        }
      }

      await controller.setPlaybackSpeed(speed);
      if (mounted && requestId == _speedRequestId) {
        setState(() => _currentSpeed = speed);
      }
    } finally {
      if (requestId == _speedRequestId) {
        _isApplyingSpeed = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_fileMissing) {
      return const _VideoErrorView(
        icon: Icons.videocam_off_outlined,
        message: 'Nie znaleziono pliku wideo na urządzeniu',
      );
    }

    if (_errorMessage != null) {
      return _VideoErrorView(
        icon: Icons.error_outline,
        message: _errorMessage!,
        onRetry: _initializePlayer,
      );
    }

    final chewieController = _chewieController;
    if (_isLoading || chewieController == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          color: Colors.black,
          child: const AspectRatio(
            aspectRatio: 16 / 9,
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      );
    }

    final ratio = _videoController?.value.aspectRatio ?? (16 / 9);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: Colors.black,
            child: AspectRatio(
              aspectRatio: ratio > 0 ? ratio : 16 / 9,
              child: Chewie(controller: chewieController),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const Icon(Icons.speed_rounded, size: 16),
              const SizedBox(width: 6),
              for (final speed in StepVideoPlayer.quickSlowMoSpeeds)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('${_formatSpeed(speed)}×'),
                    selected: (_currentSpeed - speed).abs() < 0.01,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => _setSpeed(speed),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static String _formatSpeed(double speed) {
    if (speed == speed.roundToDouble()) {
      return speed.toInt().toString();
    }
    return speed.toString();
  }
}

class _VideoErrorView extends StatelessWidget {
  const _VideoErrorView({
    required this.icon,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32, color: colorScheme.error),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Spróbuj ponownie'),
            ),
          ],
        ],
      ),
    );
  }
}
