import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

enum MatchStatus { live, upcoming }

extension MatchStatusLabel on MatchStatus {
  String get label {
    return switch (this) {
      MatchStatus.live => 'En vivo',
      MatchStatus.upcoming => 'Próximamente',
    };
  }

  Color get color {
    return switch (this) {
      MatchStatus.live => AppColors.neonGreen,
      MatchStatus.upcoming => AppColors.orange,
    };
  }

  IconData get icon {
    return switch (this) {
      MatchStatus.live => Icons.circle,
      MatchStatus.upcoming => Icons.schedule,
    };
  }
}

class MatchEvent {
  const MatchEvent({
    required this.id,
    required this.title,
    required this.localTeam,
    required this.visitorTeam,
    required this.dateLabel,
    required this.timeLabel,
    required this.competition,
    required this.status,
    required this.venue,
    required this.price,
    required this.databaseId,
    this.youtubeUrl = '',
  });

  final String id;
  final int databaseId;
  final String title;
  final String localTeam;
  final String visitorTeam;
  final String dateLabel;
  final String timeLabel;
  final String competition;
  final MatchStatus status;
  final String venue;
  final String price;
  final String youtubeUrl;
}
