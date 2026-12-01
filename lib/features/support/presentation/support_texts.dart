import 'package:flutter/material.dart';
import 'package:on_air/design_system/components/status_chip.dart';
import 'package:on_air/design_system/icons/app_icons.dart';
import 'package:on_air/features/support/domain/support_case.dart';
import 'package:on_air/l10n/generated/app_localizations.dart';

/// The leading glyph for a case card, picked from the case type so a guest can
/// scan the list by subject (booking, payment, …) at a glance.
IconData supportTypeIcon(CaseType type) => switch (type) {
  CaseType.booking => AppIcons.calendarMonthOutlined,
  CaseType.payment => AppIcons.creditcard,
  CaseType.refund => AppIcons.replay,
  CaseType.propertyIssue => AppIcons.homeOutlined,
  CaseType.other => AppIcons.chatBubble,
  CaseType.damageDispute => AppIcons.gavel,
  CaseType.complaint => AppIcons.warningOutline,
  CaseType.stayException => AppIcons.eventBusy,
  _ => AppIcons.helpOutline,
};

String supportTypeLabel(CaseType type, AppLocalizations l10n) => switch (type) {
  CaseType.booking => l10n.supportTypeBooking,
  CaseType.payment => l10n.supportTypePayment,
  CaseType.refund => l10n.supportTypeRefund,
  CaseType.propertyIssue => l10n.supportTypePropertyIssue,
  CaseType.other => l10n.supportTypeOther,
  CaseType.damageDispute => l10n.supportTypeDamageDispute,
  CaseType.complaint => l10n.supportTypeComplaint,
  CaseType.stayException => l10n.supportTypeStayException,
  _ => l10n.supportTypeUnknown,
};

SupportCaseStatus supportStatus(CaseStatus status) => switch (status) {
  CaseStatus.open => SupportCaseStatus.open,
  CaseStatus.inProgress => SupportCaseStatus.inProgress,
  CaseStatus.waitingUser => SupportCaseStatus.waitingUser,
  CaseStatus.resolved => SupportCaseStatus.resolved,
  CaseStatus.closed => SupportCaseStatus.closed,
  _ => SupportCaseStatus.unknown,
};
