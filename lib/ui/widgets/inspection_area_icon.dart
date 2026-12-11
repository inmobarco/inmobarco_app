import 'package:flutter/material.dart';

/// Ícono de una sección del inventario según su slug.
IconData inspectionAreaIcon(String areaType) => switch (areaType) {
  'general' => Icons.door_front_door_outlined,
  'cocina' => Icons.kitchen_outlined,
  'bano' => Icons.bathtub_outlined,
  'sala' => Icons.weekend_outlined,
  'habitacion' => Icons.bed_outlined,
  'util' => Icons.inventory_2_outlined,
  'parqueadero' => Icons.local_parking_outlined,
  'balcon' => Icons.balcony_outlined,
  'lavadero' => Icons.local_laundry_service_outlined,
  'estudio' => Icons.desk_outlined,
  _ => Icons.photo_library_outlined,
};
