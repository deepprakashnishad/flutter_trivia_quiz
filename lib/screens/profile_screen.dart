import 'package:flash_trivia_quiz/models/history_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getwidget/getwidget.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../models/user_stats.dart';
import '../providers/game_providers.dart';
import '../state/auth/auth_provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userStats = ref.watch(userStatsProvider); // Implement this provider
    final user = ref.watch(authProvider).user; // Get current user

    return Scaffold(
      appBar: AppBar(
        title: Text('Profile', style: GoogleFonts.poppins()),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _UserInfoSection(user),
            const SizedBox(height: 24),
            _StatsSection(userStats as UserStats),
            const SizedBox(height: 24),
            _HistorySection(),
          ],
        ),
      ),
    );
  }
}

class _UserInfoSection extends StatelessWidget {
  final User user;

  const _UserInfoSection(this.user);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: NetworkImage(user.avatarUrl ?? ''),
            child: user.avatarUrl == null
                ? Icon(Icons.person, size: 40)
                : null,
          ),
          const SizedBox(height: 8),
          Text(user.name, style: GoogleFonts.poppins(fontSize: 20)),
          Text(user.email, style: GoogleFonts.poppins(color: Colors.grey)),
          const SizedBox(height: 16),
          GFButton(
            onPressed: () {},
            text: 'Edit Profile',
            size: GFSize.SMALL,
            type: GFButtonType.outline,
          ),
        ],
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  final UserStats stats;

  const _StatsSection(this.stats);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your Stats', style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem('Rounds Played', stats.roundsPlayed.toString()),
                _StatItem('Wins', stats.wins.toString()),
                _StatItem('Win Rate', '${stats.winPercentage}%'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.poppins(
            fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.poppins(
            fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _HistorySection extends ConsumerWidget {
  const _HistorySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(userHistoryProvider); // Implement this provider

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('Recent Activity',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        history.when(
          data: (histories) {
            if (histories.isEmpty) {
              return const EmptyState(message: 'No history available');
            }

            return Column(
              children: histories
                  .map((history) => _HistoryItem(history))
                  .toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('Error: $e')),
        )
      ],
    );
  }
}

extension on AsyncValue<List<HistoryEntry>> {
  get isEmpty => null;
}

class _HistoryItem extends StatelessWidget {
  final HistoryEntry entry;

  const _HistoryItem(this.entry);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _getStatusColor(entry.status),
          shape: BoxShape.circle,
        ),
        child: Icon(_getStatusIcon(entry.status), color: Colors.white),
      ),
      title: Text(entry.roundTitle, style: GoogleFonts.poppins()),
      subtitle: Text(
        '${DateFormat.yMMMd().format(entry.date)} • ${entry.category}',
        style: GoogleFonts.poppins(fontSize: 12),
      ),
      trailing: Text('\$${entry.amount.toStringAsFixed(2)}',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: entry.amount >= 0 ? Colors.green : Colors.red,
          )),
    );
  }

  Color _getStatusColor(HistoryStatus status) {
    switch (status) {
      case HistoryStatus.win: return Colors.green;
      case HistoryStatus.lose: return Colors.red;
      case HistoryStatus.draw: return Colors.orange;
      case HistoryStatus.pending: return Colors.blue;
    }
  }

  IconData _getStatusIcon(HistoryStatus status) {
    switch (status) {
      case HistoryStatus.win: return Icons.emoji_events;
      case HistoryStatus.lose: return Icons.thumb_down;
      case HistoryStatus.draw: return Icons.emoji_people;
      case HistoryStatus.pending: return Icons.hourglass_empty;
    }
  }
}