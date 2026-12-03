import 'package:flutter/material.dart';
import 'package:fynans/entities/payee.dart';

/// The icon for a person's type.
IconData personTypeIcon(PersonType type) => switch (type) {
      PersonType.person => Icons.person,
      PersonType.merchant => Icons.storefront,
      PersonType.unsorted => Icons.question_mark,
    };
