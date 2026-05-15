import 'package:flutter/foundation.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

/// Utility class to extract audio stream URLs directly from YouTube videos.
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
}
