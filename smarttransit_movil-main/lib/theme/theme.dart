// File: lib/theme/theme.dart
import 'package:flutter/material.dart';

class SmartTransitColors {
  static const verdeFondo      = Color(0xFF033019); // Fondo app y appbar
  static const verdePrincipal  = Color(0xFF84BD53); // Botón primario, acentos
  static const verdeInput      = Color(0xFF829B4F); // Fondo inputs
  static const verdeSecundario = Color(0xFF416352); // Detalles oscuros
  static const verdeLima       = Color(0xFFB2C52D); // Acentos lime
  static const blanco          = Color(0xFFF3F6F2); // No blanco puro, para contrastes suaves
  static const grisTexto       = Color(0xFFB2C52D); // Gris con tinte lime
  static const rojo            = Color(0xFFD32F2F); // Errores y alerts
  static const fondoTarjeta    = Color(0xFF416352); // Fondo para tarjetas
}

final ThemeData smartTransitTheme = ThemeData(
  fontFamily: 'Poppins',
  scaffoldBackgroundColor: SmartTransitColors.verdeFondo,
  primaryColor: SmartTransitColors.verdePrincipal,
  colorScheme: const ColorScheme.light(
    primary: SmartTransitColors.verdePrincipal,
    secondary: SmartTransitColors.verdeLima,
    error: SmartTransitColors.rojo,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    surface: SmartTransitColors.verdeFondo,
    onSurface: SmartTransitColors.verdeSecundario,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: SmartTransitColors.verdeFondo,
    elevation: 0,
    titleTextStyle: TextStyle(
      color: SmartTransitColors.verdePrincipal,
      fontWeight: FontWeight.bold,
      fontSize: 21,
    ),
    iconTheme: IconThemeData(color: SmartTransitColors.verdeLima),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: SmartTransitColors.verdeInput.withOpacity(0.16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide.none,
    ),
    labelStyle: const TextStyle(color: SmartTransitColors.blanco),
    prefixIconColor: SmartTransitColors.blanco,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: SmartTransitColors.verdePrincipal,
      foregroundColor: Colors.white,
      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      padding: const EdgeInsets.symmetric(vertical: 16),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: SmartTransitColors.verdePrincipal,
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, decoration: TextDecoration.underline),
    ),
  ),
  cardTheme: CardThemeData(
    color: SmartTransitColors.verdeSecundario.withOpacity(0.18),
    elevation: 0,
    margin: const EdgeInsets.all(0),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: SmartTransitColors.rojo,
    contentTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
  ),
);
