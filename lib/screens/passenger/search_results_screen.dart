import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../data/ride_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/ride_card.dart';
import 'ride_details_screen.dart';

/// Displays rides filtered by the passenger's search criteria.
class SearchResultsScreen extends StatelessWidget {
  const SearchResultsScreen({
    super.key,
    required this.from,
    required this.to,
    this.date,
    this.womenOnly = false,
  });

  final String from;
  final String to;
  final DateTime? date;
  final bool womenOnly;

  String _buildSummary() {
    final parts = <String>[];
    if (from.isNotEmpty || to.isNotEmpty) {
      parts.add(
        '${from.isEmpty ? 'Any' : from} → ${to.isEmpty ? 'Any' : to}',
      );
    } else {
      parts.add('All routes');
    }
    if (date != null) {
      parts.add(Formatters.formatDate(date!));
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RideRepository>();
    final results = repo.searchRides(
      from: from,
      to: to,
      date: date,
      womenOnly: womenOnly,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search Results',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Active filter summary bar
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(
                horizontal: AppTheme.horizontalPadding,
                vertical: 8,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.softSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accent),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_list_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _buildSummary(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${results.length} found',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matching rides',
                      subtitle:
                          'Try clearing the date or searching for a broader city name.',
                      actionLabel: 'Modify Search',
                      onAction: () => Navigator.pop(context),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.horizontalPadding,
                        vertical: 12,
                      ),
                      itemCount: results.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final ride = results[index];
                        return RideCard(
                          ride: ride,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    RideDetailsScreen(rideId: ride.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
