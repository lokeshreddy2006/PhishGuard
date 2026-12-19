// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/input_type.dart';
import '../models/nav_section.dart';
import '../providers/navigation_provider.dart';
import '../providers/submission_provider.dart';
import '../theme/phishguard_theme.dart';
import '../widgets/footer.dart';
import '../widgets/human_review_dashboard.dart';
import '../widgets/phase_placeholder_sections.dart';
import '../widgets/scam_trends_dashboard.dart';
import '../widgets/top_nav_bar.dart';
import 'home_screen.dart';

/// Top-level responsive shell hosting header navigation, active view, and footer.
class PhishGuardShell extends ConsumerStatefulWidget {
  const PhishGuardShell({super.key});

  @override
  ConsumerState<PhishGuardShell> createState() => _PhishGuardShellState();
}

class _PhishGuardShellState extends ConsumerState<PhishGuardShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _navigateTo(
    PhishGuardSection section, {
    SubmissionInputType? preferredInputType,
  }) {
    if (preferredInputType != null) {
      ref
          .read(submissionControllerProvider.notifier)
          .selectInputType(preferredInputType);
    }
    ref.read(navigationControllerProvider.notifier).selectSection(section);

    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeSection = ref.watch(navigationControllerProvider);
    final isMobile =
        MediaQuery.sizeOf(context).width < PhishGuardBreakpoints.mobile;

    final bodyContent = switch (activeSection) {
      PhishGuardSection.check => const PhishGuardHomeScreen(
        key: ValueKey('section_check'),
      ),
      PhishGuardSection.jobOffers => JobOffersOverviewSection(
        key: const ValueKey('section_job_offers'),
        onOpenJobOfferInput: () => _navigateTo(
          PhishGuardSection.check,
          preferredInputType: SubmissionInputType.jobOffer,
        ),
      ),
      PhishGuardSection.humanReview => HumanReviewDashboard(
        key: const ValueKey('section_human_review'),
        onReturnToCheck: () => _navigateTo(PhishGuardSection.check),
      ),
      PhishGuardSection.scamTrends => const ScamTrendsDashboard(
        key: ValueKey('section_scam_trends'),
      ),
      PhishGuardSection.howItWorks => HowItWorksSection(
        key: const ValueKey('section_how_it_works'),
        onStartCheck: (preferred) => _navigateTo(
          PhishGuardSection.check,
          preferredInputType: preferred,
        ),
      ),
    };

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: PhishGuardColors.background,
      endDrawer: PhishGuardNavDrawer(
        activeSection: activeSection,
        onSelectSection: _navigateTo,
      ),
      body: Column(
        children: [
          PhishGuardTopNavBar(
            activeSection: activeSection,
            onSelectSection: _navigateTo,
            onOpenMobileMenu: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: PhishGuardSpacing.maxContentWidth,
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          isMobile ? 16 : 24,
                          isMobile ? 16 : 28,
                          isMobile ? 16 : 24,
                          isMobile ? 40 : 56,
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeIn,
                          child: bodyContent,
                        ),
                      ),
                    ),
                  ),
                  PhishGuardFooter(onSelectSection: _navigateTo),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
