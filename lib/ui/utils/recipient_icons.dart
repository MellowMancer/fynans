import 'package:flutter/material.dart';
import 'package:fynans/entities/payee.dart';

/// The icon for a recipient's type.
IconData recipientTypeIcon(RecipientType type) => switch (type) {
      RecipientType.person => Icons.person,
      RecipientType.merchant => Icons.storefront,
      RecipientType.unsorted => Icons.question_mark,
    };
