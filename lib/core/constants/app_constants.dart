import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const appName = 'Bolso Jovem';
const appTagline = 'Aprenda a cuidar do seu dinheiro';

const primaryGreen = Color(0xFF22C55E);
const darkBlue = Color(0xFF0F172A);
const lightGray = Color(0xFFF1F5F9);
const yellowAccent = Color(0xFFFACC15);

final moneyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
final dateFormat = DateFormat('dd/MM/yyyy');

const educationalDisclaimer =
    'Este aplicativo é educativo. Os valores registrados são simulações e não representam uma conta bancária real.';
