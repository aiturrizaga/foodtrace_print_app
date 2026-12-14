import 'dart:typed_data';
import 'package:flutter/material.dart' show FontWeight;

import '../../../core/errors/failures.dart';
import '../base.dart';
import '../builders/label_canvas.dart';
import '../builders/styles/alignment.dart';
import '../builders/styles/text_style.dart';

/// Production batch label template.
///
/// Layout: centered uppercase header, separator, four fields (LOTE,
/// PRODUCCION, PRODUCTO, OPERADOR) with QR code positioned at the right.
///
/// The QR encodes the `qr` field exactly as received: its content is built
/// by the backend, so changing the QR format never requires changing this app.
class ProductionTemplate implements BaseTemplate {
  @override
  String get displayName => 'Producción';

  @override
  Future<Uint8List> build(Map<String, String> data) async {
    return LabelCanvas(width: 696)
        .border(thickness: 4)
        .header(
          text: data['empresa'] ?? '',
          style: const LabelTextStyle(
            size: 42,
            weight: FontWeight.bold,
            transform: TextTransform.uppercase,
            alignment: LabelAlignment.center,
          ),
        )
        .separator(thickness: 3)
        .field(
          label: 'LOTE:',
          value: data['lote'] ?? '',
          valueStyle: LabelTextStyle(weight: FontWeight.bold),
        )
        .field(
          label: 'PRODUCCION:',
          value: data['produccion'] ?? '',
          valueStyle: LabelTextStyle(weight: FontWeight.bold),
        )
        .field(
          label: 'PRODUCTO:',
          value: data['producto'] ?? '',
          valueStyle: LabelTextStyle(weight: FontWeight.bold),
        )
        .field(
          label: 'OPERADOR:',
          value: data['operador'] ?? '',
          valueStyle: LabelTextStyle(weight: FontWeight.bold),
        )
        .qr(
          value: _requireQrValue(data),
          position: QrPosition.right,
          sizeRatio: 0.30,
        )
        .render();
  }

  String _requireQrValue(Map<String, String> data) {
    final value = data['qr']?.trim() ?? '';
    if (value.isEmpty) {
      throw const TemplateFailure('Missing "qr" field for the production label.');
    }
    return value;
  }
}
