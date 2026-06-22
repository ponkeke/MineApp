import 'package:cloud_firestore/cloud_firestore.dart';

class ProductoModel {
  final String? id;
  final String nombre;
  final String codigo;
  final String descripcion;
  final String categoria;
  final String proveedor;
  final double precio;
  final int stock;
  final String imagenPrincipal;
  final List<String> imagenes;
  final List<String> coloresDisponibles;
  final bool estado;
  final DateTime? fechaCreacion;

  ProductoModel({
    this.id,
    required this.nombre,
    required this.codigo,
    required this.descripcion,
    required this.categoria,
    required this.proveedor,
    required this.precio,
    required this.stock,
    this.imagenPrincipal = '',
    this.imagenes = const [],
    this.coloresDisponibles = const [],
    this.estado = true,
    this.fechaCreacion,
  });

  ProductoModel copyWith({
    String? id,
    String? nombre,
    String? codigo,
    String? descripcion,
    String? categoria,
    String? proveedor,
    double? precio,
    int? stock,
    String? imagenPrincipal,
    List<String>? imagenes,
    List<String>? coloresDisponibles,
    bool? estado,
    DateTime? fechaCreacion,
  }) {
    return ProductoModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      codigo: codigo ?? this.codigo,
      descripcion: descripcion ?? this.descripcion,
      categoria: categoria ?? this.categoria,
      proveedor: proveedor ?? this.proveedor,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      imagenPrincipal: imagenPrincipal ?? this.imagenPrincipal,
      imagenes: imagenes ?? this.imagenes,
      coloresDisponibles: coloresDisponibles ?? this.coloresDisponibles,
      estado: estado ?? this.estado,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'codigo': codigo,
      'descripcion': descripcion,
      'categoria': categoria,
      'proveedor': proveedor,
      'precio': precio,
      'stock': stock,
      'imagenPrincipal': imagenPrincipal,
      'imagenes': imagenes,
      'coloresDisponibles': coloresDisponibles,
      'estado': estado,
      'fechaCreacion': fechaCreacion ?? FieldValue.serverTimestamp(),
    };
  }

  factory ProductoModel.fromMap(Map<String, dynamic> map, String? docId) {
    return ProductoModel(
      id: docId,
      nombre: map['nombre'] as String? ?? '',
      codigo: map['codigo'] as String? ?? '',
      descripcion: map['descripcion'] as String? ?? '',
      categoria: map['categoria'] as String? ?? '',
      proveedor: map['proveedor'] as String? ?? '',
      precio: (map['precio'] as num?)?.toDouble() ?? 0.0,
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      imagenPrincipal: map['imagenPrincipal'] as String? ?? '',
      imagenes: (map['imagenes'] as List<dynamic>?)?.cast<String>() ?? [],
      coloresDisponibles: (map['coloresDisponibles'] as List<dynamic>?)?.cast<String>() ?? [],
      estado: map['estado'] as bool? ?? true,
      fechaCreacion: (map['fechaCreacion'] as dynamic)?.toDate(),
    );
  }

  factory ProductoModel.fromJson(Map<String, dynamic> json) {
    return ProductoModel(
      nombre: json['nombre'] as String? ?? '',
      codigo: json['codigo'] as String? ?? '',
      descripcion: json['descripcion'] as String? ?? '',
      categoria: json['categoria'] as String? ?? '',
      proveedor: json['proveedor'] as String? ?? '',
      precio: (json['precio'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      imagenPrincipal: json['imagenPrincipal'] as String? ?? '',
      imagenes: (json['imagenes'] as List<dynamic>?)?.cast<String>() ?? [],
      coloresDisponibles: (json['coloresDisponibles'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }
}
