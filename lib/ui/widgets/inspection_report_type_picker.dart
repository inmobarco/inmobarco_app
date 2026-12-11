import 'package:flutter/material.dart';

import '../../core/constants/inspection_constants.dart';

/// Pregunta el tipo de diligencia de un inventario nuevo. Null si el asesor
/// cierra sin elegir.
Future<InspectionReportType?> pickInspectionReportType(BuildContext context) =>
    showModalBottomSheet<InspectionReportType>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Tipo de diligencia',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            for (final type in InspectionReportType.values)
              ListTile(
                leading: Icon(inspectionReportTypeIcon(type)),
                title: Text(type.label),
                onTap: () => Navigator.pop(context, type),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

IconData inspectionReportTypeIcon(InspectionReportType type) => switch (type) {
  InspectionReportType.moveIn => Icons.key_outlined,
  InspectionReportType.moveOut => Icons.assignment_return_outlined,
};
