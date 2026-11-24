import 'package:flutter/material.dart';

/// Gaya kolom isian yang seragam di seluruh form
InputDecoration dekorasiInput(String label, IconData ikon, {Widget? akhiran}) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(ikon),
    suffixIcon: akhiran,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  );
}
