import '../../core/constants/inspection_checklist.dart';

/// A qué está ligada una foto: un elemento del checklist o una toma guiada. Una foto sin vínculo es "libre" y no lleva [InspectionPhotoLink].
class InspectionPhotoLink {
  const InspectionPhotoLink.item(String this.itemId) : shotSlot = null;

  const InspectionPhotoLink.shot(InspectionShotSlot this.shotSlot)
    : itemId = null;

  /// Exactamente uno de los dos no es null.
  final String? itemId;
  final InspectionShotSlot? shotSlot;

  static const _item = 'item';
  static const _shot = 'shot';

  /// Vínculo a un contador, que ya no existe (esquema v3). Un archivo
  /// pendiente con él se guarda como foto libre: ver [isRetired].
  static const _retiredMeter = 'meter';

  /// Texto para el nombre del archivo pendiente: `item-<id>` o
  /// `shot-<slot>`. Sin `__`, que separa los campos del nombre.
  String encode() => switch (this) {
    InspectionPhotoLink(itemId: final id?) => '$_item-$id',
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
      other.shotSlot == shotSlot;

  @override
  int get hashCode => Object.hash(itemId, shotSlot);

  /// [text] es un vínculo que ya no se usa (`meter-<id>`).
  static bool isRetired(String text) => text.startsWith('$_retiredMeter-');

  @override
  String toString() => 'InspectionPhotoLink(${encode()})';
}
