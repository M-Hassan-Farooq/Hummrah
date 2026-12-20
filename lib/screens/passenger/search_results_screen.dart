import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/connectivity_service.dart';
import '../../utils/formatters.dart';
import '../../data/ride_repository.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/ride_card.dart';
import 'ride_details_screen.dart';

/// Displays rides filtered by the passenger's search criteria with
/// loading skeleton, pull-to-refresh, and error/retry handling.
class SearchResultsScreen extends StatefulWidget {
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

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults({bool clearError = false}) async {
    if (clearError && mounted) {
      context.read<ConnectivityService>().clearSimulatedError();
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  String _buildSummary() {
    final parts = <String>[];
    if (widget.from.isNotEmpty || widget.to.isNotEmpty) {
      parts.add(
        '${widget.from.isEmpty ? 'Any' : widget.from} → ${widget.to.isEmpty ? 'Any' : widget.to}',
      );
    } else {
      parts.add('All routes');
    }
    if (widget.date != null) {
      parts.add(Formatters.formatDate(widget.date!));
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RideRepository>();
    final connectivity = context.watch<ConnectivityService>();
    final results = repo.searchRides(
      from: widget.from,
      to: widget.to,
      date: widget.date,
      womenOnly: widget.womenOnly,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppStrings.searchResults,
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
                vertical: AppTheme.space8,
              ),
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppTheme.space16,
                vertical: AppTheme.space12,
              ),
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
                  const SizedBox(width: AppTheme.space8),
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
                    _isLoading ? '...' : '${results.length} found',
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
              child: _isLoading
                  ? const RideListSkeleton()
                  : connectivity.simulateError
                      ? EmptyState.error(
                          onRetry: () => _loadResults(clearError: true),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: () => _loadResults(clearError: true),
                          child: results.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    EmptyState(
                                      icon: Icons.search_off_rounded,
                                      title: AppStrings.noMatchingRides,
                                      subtitle: AppStrings.noMatchingRidesSub,
                                      actionLabel: AppStrings.modifySearch,
                                      onAction: () => Navigator.pop(context),
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppTheme.horizontalPadding,
                                    vertical: AppTheme.space12,
                                  ),
                                  itemCount: results.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: AppTheme.space12),
                                  itemBuilder: (context, index) {
                                    final ride = results[index];
                                    return RideCard(
                                      ride: ride,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute<void>(
                                            builder: (_) => RideDetailsScreen(
                                              rideId: ride.id,
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
