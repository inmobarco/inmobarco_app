import '../../core/constants/inspection_checklist.dart';

/// A qué está ligada una foto: un elemento del checklist, un contador o una
/// toma guiada. Una foto sin vínculo es "libre" y no lleva [InspectionPhotoLink].
class InspectionPhotoLink {
  const InspectionPhotoLink.item(String this.itemId)
    : meterId = null,
      shotSlot = null;

  const InspectionPhotoLink.meter(String this.meterId)
    : itemId = null,
      shotSlot = null;

  const InspectionPhotoLink.shot(InspectionShotSlot this.shotSlot)
    : itemId = null,
      meterId = null;

  /// Exactamente uno de los tres no es null.
  final String? itemId;
  final String? meterId;
  final InspectionShotSlot? shotSlot;

  static const _item = 'item';
  static const _meter = 'meter';
  static const _shot = 'shot';

  /// Texto para el nombre del archivo pendiente: `item-<id>`, `meter-<id>` o
  /// `shot-<slot>`. Sin `__`, que separa los campos del nombre.
  String encode() => switch (this) {
    InspectionPhotoLink(itemId: final id?) => '$_item-$id',
    InspectionPhotoLink(meterId: final id?) => '$_meter-$id',
    _ => '$_shot-${shotSlot!.value}',
  };

  /// Null si [text] no es un vínculo válido.
  static InspectionPhotoLink? decode(String text) {
    final dash = text.indexOf('-');
    if (dash <= 0 || dash == text.length - 1) return null;
    final value = text.substring(dash + 1);
    switch (text.substring(0, dash)) {
      case _item:
        return InspectionPhotoLink.item(value);
      case _meter:
        return InspectionPhotoLink.meter(value);
      case _shot:
        final slot = InspectionShotSlot.fromValue(value);
        return slot == null ? null : InspectionPhotoLink.shot(slot);
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is InspectionPhotoLink &&
      other.itemId == itemId &&
      other.meterId == meterId &&
      other.shotSlot == shotSlot;

  @override
  int get hashCode => Object.hash(itemId, meterId, shotSlot);

  @override
  String toString() => 'InspectionPhotoLink(${encode()})';
}
