// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Top-level navigation sections in PhishGuard.
enum PhishGuardSection {
  check(
    label: 'Check',
    icon: Icons.shield_outlined,
  ),
  jobOffers(
    label: 'Job Offers',
    icon: Icons.work_outline_rounded,
  ),
  humanReview(
    label: 'Human Review',
    icon: Icons.support_agent_outlined,
  ),
  scamTrends(
    label: 'Scam Trends',
    icon: Icons.insights_outlined,
  ),
  howItWorks(
    label: 'How It Works',
    icon: Icons.route_outlined,
  );

  const PhishGuardSection({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}
