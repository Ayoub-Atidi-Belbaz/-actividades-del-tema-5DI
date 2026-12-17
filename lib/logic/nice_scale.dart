import 'dart:math' as math;

/// Calcula una escala «redonda» para el eje Y de un gráfico.
///
/// Para un máximo de 7.340 € y unas 5 divisiones devuelve
/// [0, 2000, 4000, 6000, 8000]: valores fáciles de leer que siempre
/// quedan por encima del dato mayor.
List<double> niceTicks(double maxValue, {int targetTicks = 5}) {
  if (maxValue <= 0 || maxValue.isNaN || maxValue.isInfinite) {
    return const [0, 1];
  }
  final rawStep = maxValue / targetTicks;
  final magnitude = math.pow(10, (math.log(rawStep) / math.ln10).floor()).toDouble();
  final residual = rawStep / magnitude;
  final double niceResidual;
  if (residual <= 1) {
    niceResidual = 1;
  } else if (residual <= 2) {
    niceResidual = 2;
  } else if (residual <= 2.5) {
    niceResidual = 2.5;
  } else if (residual <= 5) {
    niceResidual = 5;
  } else {
    niceResidual = 10;
  }
  final step = niceResidual * magnitude;
  final top = (maxValue / step).ceil() * step;
  final count = (top / step).round();
  return [for (var i = 0; i <= count; i++) i * step];
}
