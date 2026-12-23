String formatRupiah(int angka) {
  final s = angka.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp $buf';
}
// formatRupiah(85000) -> "Rp 85.000"
// formatRupiah(1250000) -> "Rp 1.250.000"
