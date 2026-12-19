import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_signoff.dart';
import 'package:inmobarco_app/domain/models/inspection_signer.dart';

void main() {
  InspectionSignerInput signer({
    String fullName = 'Ana María Pérez',
    InspectionDocumentType? documentType = InspectionDocumentType.cc,
    String documentNumber = '1037000111',
    String phone = '3001234567',
    InspectionSignerCapacity? capacity = InspectionSignerCapacity.tenant,
    String? companyName,
    String? companyNit,
  }) => InspectionSignerInput(
    fullName: fullName,
    documentType: documentType,
    documentNumber: documentNumber,
    phone: phone,
    capacity: capacity,
    companyName: companyName,
    companyNit: companyNit,
  );

  test('normalizes like the server', () {
    final s = signer(
      fullName: '  Ana   María  Pérez ',
      documentNumber: '1.037.000 111',
      phone: '+57 (300) 123-45.67',
      companyName: 'Sobra SAS',
      companyNit: '900123456',
    ).normalized();
    expect(s.fullName, 'Ana María Pérez');
    expect(s.documentNumber, '1037000111');
    expect(s.phone, '+573001234567');
    // Sin representante legal, la empresa no va.
    expect(s.companyName, isNull);
    expect(s.companyNit, isNull);
  });

  test('a passport keeps letters, in capitals', () {
    final s = signer(
      documentType: InspectionDocumentType.pa,
      documentNumber: 'ab-123456',
    );
    expect(s.normalized().documentNumber, 'AB-123456');
    expect(s.errors(), isEmpty);
  });

  test('each field follows the API limits', () {
    expect(signer().isValid, isTrue);
    final errors = signer(
      fullName: 'Al',
      documentType: null,
      documentNumber: '12_34',
      phone: '300 12',
      capacity: null,
    ).errors();
    expect(errors.keys, {
      InspectionSignerField.fullName,
      InspectionSignerField.documentType,
      InspectionSignerField.documentNumber,
      InspectionSignerField.phone,
      InspectionSignerField.capacity,
    });
    expect(signer(fullName: 'A' * 151).errors().keys, {
      InspectionSignerField.fullName,
    });
    expect(signer(documentNumber: '1' * 21).isValid, isFalse);
    expect(signer(phone: '1' * 16).isValid, isFalse);
    expect(signer(phone: '+1234567').isValid, isTrue);
    expect(signer(phone: '30012ab567').isValid, isFalse);
  });

  test('a legal representative needs the company and its NIT', () {
    const rep = InspectionSignerCapacity.legalRepresentative;
    expect(signer(capacity: rep).errors().keys, {
      InspectionSignerField.companyName,
      InspectionSignerField.companyNit,
    });
    for (final nit in ['900123456', '900.123.456-7', '123456', '1234567890']) {
      expect(
        signer(capacity: rep, companyName: 'Acme SAS', companyNit: nit).isValid,
        isTrue,
        reason: nit,
      );
    }
    for (final nit in ['12345', '12345678901', '900123456-78', 'ABC123456']) {
      expect(
        signer(capacity: rep, companyName: 'Acme SAS', companyNit: nit).isValid,
        isFalse,
        reason: nit,
      );
    }
    // De 2 a 200 caracteres, contados con los espacios ya juntados.
    const long = 'Inversiones y Construcciones del Valle de Aburrá S.A.S. BIC';
    for (final (name, valid) in [
      ('A', false),
      ('AB', true),
      ('  $long  ', true),
      ('A' * 200, true),
      ('A' * 201, false),
      ('${'AB ' * 66}AB', true),
      ('${'AB  ' * 66}ABC', false),
    ]) {
      expect(
        signer(
          capacity: rep,
          companyName: name,
          companyNit: '900123456',
        ).errors().containsKey(InspectionSignerField.companyName),
        !valid,
        reason: name,
      );
    }
    expect(
      signer(
        capacity: rep,
        companyName: 'Acme SAS',
        companyNit: '900.123.456-7',
      ).normalized().companyNit,
      '900123456-7',
    );
  });
}
