import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_service/audio_service.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'kd_youtube_extractor.dart';

/// An audio handler for audio_service that perfectly plays YouTube videos in the background.
class KdYoutubeAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  final YoutubeExplode _yt = YoutubeExplode();

  final String? corsProxyUrl;

  int _retryCount = 0;
  static const int _maxRetries = 3;
  Duration _lastKnownPosition = Duration.zero;

  // ლოკალური ცვლადები pub.dev-ის rxdart ერორების თავიდან ასაცილებლად
  MediaItem? _currentItem;
  PlaybackState _currentState = PlaybackState();

  void _updateMediaItem(MediaItem item) {
    _currentItem = item;
    mediaItem.add(item);
  }

  void _updatePlaybackState(PlaybackState state) {
    _currentState = state;
    playbackState.add(state);
  }

  KdYoutubeAudioHandler({this.corsProxyUrl}) {
    _player.playbackEventStream.listen(_broadcastState);

    _player.positionStream.listen((pos) {
      _lastKnownPosition = pos;
    });

    _player.durationStream.listen((duration) {
      if (duration != null && _currentItem != null) {
        _updateMediaItem(_currentItem!.copyWith(duration: duration));
      }
    });

    _player.playbackEventStream.listen(
      null,
      onError: (Object e, StackTrace st) {
        debugPrint('KdYoutubeAudioHandler stream error: $e');
        _handleStreamRetry();
      },
    );
  }

  void _broadcastState(PlaybackEvent event) {
    _updatePlaybackState(
      _currentState.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (_player.playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: const {
          ProcessingState.idle: AudioProcessingState.idle,
          ProcessingState.loading: AudioProcessingState.loading,
          ProcessingState.buffering: AudioProcessingState.buffering,
          ProcessingState.ready: AudioProcessingState.ready,
          ProcessingState.completed: AudioProcessingState.completed,
        }[_player.processingState]!,
        playing: _player.playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: event.currentIndex,
      ),
    );
  }

  Future<void> _handleStreamRetry() async {
    if (_retryCount >= _maxRetries || _currentItem == null) {
      _retryCount = 0;
      return;
    }
    _retryCount++;
    final savedPosition = _lastKnownPosition;
    await Future.delayed(Duration(milliseconds: 500 * _retryCount));

    final item = _currentItem!;
    await playFromYoutube(
      videoId: item.id,
      title: item.title,
      artist: item.artist ?? 'Unknown',
      artUri: item.artUri?.toString(),
      resumeFrom: savedPosition,
    );
  }

  /// Initiates playback of a YouTube video as background audio.
  /// If [title] or [artist] are not provided, they will be automatically
  /// fetched from YouTube.
  Future<void> playFromYoutube({
    required String videoId,
    String? title,
    String? artist,
    String? artUri,
    String? cookies,
    bool useMuxed = true,
    Duration? resumeFrom,
  }) async {
    try {
      _retryCount = 0;

      _updatePlaybackState(
        _currentState.copyWith(processingState: AudioProcessingState.buffering),
      );

      // Local variables for final metadata
      String finalTitle = title ?? 'YouTube Audio';
      String finalArtist = artist ?? 'Unknown Artist';
      String? finalArtUri = artUri;

      // Auto-fetch metadata if title or artist is missing
      if (title == null || artist == null || artUri == null) {
        try {
          final metadata = await KdYoutubeExtractor.getMetadata(videoId);
          if (title == null) finalTitle = metadata.title;
          if (artist == null) finalArtist = metadata.author;
          if (artUri == null) finalArtUri = metadata.thumbnailUrl;
        } catch (e) {
          debugPrint('KdYoutubeAudioHandler Metadata Fetch Error: $e');
        }
      }

      await _player.pause();
      await _player.seek(Duration.zero);

      final manifest = await _yt.videos.streamsClient.getManifest(
        VideoId(videoId),
      );

      var streamInfo = useMuxed
          ? manifest.muxed.sortByBitrate().first
          : manifest.audioOnly.sortByBitrate().first;

      String finalUrl = streamInfo.url.toString();

      if (kIsWeb && corsProxyUrl != null) {
        finalUrl = '$corsProxyUrl$finalUrl';
      }

      final streamHeaders = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
        if (cookies != null && cookies.isNotEmpty) 'Cookie': cookies,
      };

      final item = MediaItem(
        id: videoId,
        album: "YouTube Audio",
        title: finalTitle,
        artist: finalArtist,
        artUri: finalArtUri != null ? Uri.parse(finalArtUri) : null,
      );

      final audioSource = AudioSource.uri(
        Uri.parse(finalUrl),
        headers: streamHeaders,
        tag: item,
      );

      _updateMediaItem(item);
      _lastKnownPosition = Duration.zero;

      await _player.setAudioSource(audioSource);
      if (resumeFrom != null && resumeFrom > Duration.zero) {
        await _player.seek(resumeFrom);
      }

      _player.play();
    } catch (e) {
      debugPrint('KdYoutubeAudioHandler Playback Error: $e');
    }
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    await _player.stop();
    return super.stop();
  }

  @override
  Future<void> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == 'dispose') {
      _yt.close();
      await _player.dispose();
    }
    return super.customAction(name, extras);
  }
}
