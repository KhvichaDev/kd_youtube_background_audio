import 'package:flutter/foundation.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

/// Represents the essential metadata of a YouTube video.
class KdVideoMetadata {
  final String id;
  final String title;
  final String author;
  final Duration? duration;
  final String thumbnailUrl;

  KdVideoMetadata({
    required this.id,
    required this.title,
    required this.author,
    this.duration,
    required this.thumbnailUrl,
  });
}

/// Utility class to extract audio stream URLs and metadata directly from YouTube videos.
class KdYoutubeExtractor {
  /// Extracts the most stable audio stream URL for a given YouTube video ID.
  static Future<String> getStreamUrl({
    required String videoId,
    bool useMuxed = true,
    String? corsProxyUrl,
  }) async {
    final yt = YoutubeExplode();
    try {
      final manifest = await yt.videos.streamsClient.getManifest(
        VideoId(videoId),
      );
      var streamInfo = useMuxed
          ? manifest.muxed.sortByBitrate().first
          : manifest.audioOnly.sortByBitrate().first;

      String finalUrl = streamInfo.url.toString();
      if (kIsWeb && corsProxyUrl != null) {
        finalUrl = '$corsProxyUrl$finalUrl';
      }
      return finalUrl;
    } finally {
      yt.close();
    }
  }

  /// Fetches essential metadata (title, author, duration, thumbnail) for a given video ID.
  static Future<KdVideoMetadata> getMetadata(String videoId) async {
    final yt = YoutubeExplode();
    try {
      final video = await yt.videos.get(VideoId(videoId));
      return KdVideoMetadata(
        id: video.id.value,
        title: video.title,
        author: video.author,
        duration: video.duration,
        thumbnailUrl: video.thumbnails.highResUrl,
      );
    } finally {
      yt.close();
    }
  }
}
