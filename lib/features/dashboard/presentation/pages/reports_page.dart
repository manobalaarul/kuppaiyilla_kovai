import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../csc/presentation/pages/csc_list_screen.dart';
import '../../domain/entities/area_progress_entity.dart';
import '../widgets/clean_process_widgets.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({
    super.key,
    required this.areas,
    required this.completedCount,
    required this.totalCollected,
    required this.totalTarget,
    required this.overallPercent,
  });

  final List<AreaProgressEntity> areas;
  final int completedCount;
  final double totalCollected;
  final double totalTarget;
  final double overallPercent;

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;

    final topArea = areas.isNotEmpty
        ? areas.fold<AreaProgressEntity>(
            areas.first,
            (best, area) => area.percent > best.percent ? area : best,
          )
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Daily Report Summary Banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.28),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.dailyReportSummary,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${totalCollected.toStringAsFixed(0)} / ${totalTarget.toStringAsFixed(0)} kg',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: overallPercent,
                  minHeight: 9,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$completedCount of ${areas.length} ${strings.areasCompleted}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Actionable Report Tiles
        OptionTile(
          icon: Icons.calendar_month_outlined,
          title: strings.dailyCollectionReport,
          subtitle: strings.dailyReportSubtitle,
          color: Colors.indigo,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${strings.dailyCollectionReport}: $totalCollected kg logged today',
                ),
              ),
            );
          },
        ),
        OptionTile(
          icon: Icons.compare_arrows_rounded,
          title: strings.wardComparison,
          subtitle: strings.wardComparisonSubtitle,
          color: AppColors.info,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${strings.wardComparison}: $completedCount completed vs ${areas.length - completedCount} pending',
                ),
              ),
            );
          },
        ),
        OptionTile(
          icon: Icons.picture_as_pdf_outlined,
          title: strings.exportPdf,
          subtitle: strings.exportPdfSubtitle,
          color: AppColors.error,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Generating PDF report for ${strings.corporationName}...',
                ),
              ),
            );
          },
        ),
        OptionTile(
          icon: Icons.photo_camera_back_outlined,
          title: strings.photoProofReview,
          subtitle: strings.photoProofSubtitle,
          color: AppColors.teal,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CscListScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 10),

        // Top Performing Area
        if (topArea != null) ...[
          Text(
            strings.topPerformingArea,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 10),
          AreaDetailCard(area: topArea),
        ],
      ],
    );
  }
}
