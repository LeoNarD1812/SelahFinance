import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../domain/semaforo.dart';
import '../theme/app_colors.dart';

/// Tarjeta escarchada con sombra suave y brillo pastel opcional; base visual de toda la app.
class Tarjeta extends StatelessWidget {
  const Tarjeta({super.key, required this.child, this.color, this.onTap, this.padding = const EdgeInsets.all(18)});

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final esOscura = color == AppColors.primario;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primario.withValues(alpha: esOscura ? 0.16 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Card(
        color: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: esOscura
                ? Colors.white.withValues(alpha: 0.12)
                : (color == null ? Colors.white.withValues(alpha: 0.95) : AppColors.borde),
            width: 1.1,
          ),
        ),
        child: Ink(
          decoration: _decoracionTarjeta(color),
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

BoxDecoration _decoracionTarjeta(Color? color) {
  final gradiente = switch (color) {
    AppColors.terracotaTinte => const [Color(0xFFFFE3D1), Color(0xFFFFF5EE)],
    AppColors.verdeTinte => const [Color(0xFFDDF6EC), Color(0xFFF3FCF8)],
    AppColors.ambarTinte => const [Color(0xFFFFECD5), Color(0xFFFFF9F0)],
    AppColors.rojoTinte => const [Color(0xFFFFE0E4), Color(0xFFFFF4F5)],
    AppColors.primario => const [Color(0xFF1F2433), Color(0xFF131620)],
    _ => null,
  };
  if (gradiente != null) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gradiente,
      ),
    );
  }
  return BoxDecoration(
    borderRadius: BorderRadius.circular(24),
    color: color ?? AppColors.superficie.withValues(alpha: 0.92),
  );
}

class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.texto, {super.key, this.accion});

  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(texto,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
          ?accion,
        ],
      ),
    );
  }
}

/// Barra de progreso redondeada (0-1).
class BarraProgreso extends StatelessWidget {
  const BarraProgreso({super.key, required this.valor, this.color = AppColors.primario, this.alto = 8});

  final double valor;
  final Color color;
  final double alto;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(alto),
      child: LinearProgressIndicator(
        value: valor.clamp(0.0, 1.0),
        minHeight: alto,
        color: color,
        backgroundColor: AppColors.chip,
      ),
    );
  }
}

/// Colores y textos del semáforo (la enumeración vive en el dominio: core/domain/semaforo.dart).
extension SemaforoUi on Semaforo {
  Color get color => switch (this) {
        Semaforo.verde => AppColors.verde,
        Semaforo.amarillo => AppColors.ambar,
        Semaforo.rojo => AppColors.rojo,
      };

  Color get tinte => switch (this) {
        Semaforo.verde => AppColors.verdeTinte,
        Semaforo.amarillo => AppColors.ambarTinte,
        Semaforo.rojo => AppColors.rojoTinte,
      };

  String get etiqueta => switch (this) {
        Semaforo.verde => 'Verde',
        Semaforo.amarillo => 'Amarillo',
        Semaforo.rojo => 'Rojo',
      };
}

class PuntoSemaforo extends StatelessWidget {
  const PuntoSemaforo(this.semaforo, {super.key, this.tamano = 14});

  final Semaforo? semaforo;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(color: semaforo?.color ?? AppColors.borde, shape: BoxShape.circle),
    );
  }
}

/// Fila "etiqueta ........ valor".
class FilaDato extends StatelessWidget {
  const FilaDato(this.etiqueta, this.valor, {super.key, this.destacado = false, this.colorValor});

  final String etiqueta;
  final String valor;
  final bool destacado;
  final Color? colorValor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final estilo = destacado ? t.titleSmall : t.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(etiqueta, style: estilo?.copyWith(color: destacado ? null : AppColors.textoSecundario))),
          const SizedBox(width: 12),
          Text(valor, style: estilo?.copyWith(fontWeight: FontWeight.w700, color: colorValor)),
        ],
      ),
    );
  }
}

/// Chip pequeño de estado (activo, bloqueado, principal…).
class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, this.color = AppColors.primario});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(texto,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
    );
  }
}

/// Confirmación antes de una acción delicada. Devuelve true si el usuario acepta.
Future<bool> confirmar(BuildContext context, {required String titulo, required String mensaje, String aceptar = 'Aceptar'}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          child: Text(aceptar),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Selector de fecha con rueda en español (reemplaza al calendario azul estándar).
Future<DateTime?> seleccionarFechaRueda(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  String titulo = 'Seleccionar fecha',
}) {
  final minFecha = DateTime(firstDate.year, firstDate.month, firstDate.day);
  final maxFecha = DateTime(lastDate.year, lastDate.month, lastDate.day, 23, 59, 59);
  var seleccionada = DateTime(initialDate.year, initialDate.month, initialDate.day);
  if (seleccionada.isBefore(minFecha)) {
    seleccionada = minFecha;
  } else if (seleccionada.isAfter(maxFecha)) {
    seleccionada = DateTime(lastDate.year, lastDate.month, lastDate.day);
  }

  return showModalBottomSheet<DateTime>(
    context: context,
    useRootNavigator: true,
    backgroundColor: AppColors.superficie,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final texto = Theme.of(context).textTheme;
      return SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      titulo,
                      style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 4),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, seleccionada),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    child: const Text('Listo'),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.borde.withValues(alpha: 0.65)),
            SizedBox(
              height: 216,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Brightness.light,
                  primaryColor: AppColors.primario,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: texto.titleMedium?.copyWith(
                      color: AppColors.texto,
                      fontWeight: FontWeight.w600,
                      fontSize: 19,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  dateOrder: DatePickerDateOrder.dmy,
                  initialDateTime: seleccionada,
                  minimumDate: minFecha,
                  maximumDate: maxFecha,
                  onDateTimeChanged: (f) => seleccionada = DateTime(f.year, f.month, f.day),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Versículo bíblico presentado dentro de un pergamino con bordes enrollados.
class PergaminoVersiculo extends StatelessWidget {
  const PergaminoVersiculo({
    super.key,
    required this.texto,
    required this.cita,
  });

  final String texto;
  final String cita;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF6E7C4),
                  Color(0xFFFFF8E8),
                  Color(0xFFF3E2BC),
                ],
              ),
              border: Border.all(color: const Color(0xFFD2B172), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7D5A2C).withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome_rounded, size: 16, color: Color(0xFFB38443)),
                const SizedBox(height: 6),
                Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(
                    color: const Color(0xFF4B351E),
                    fontStyle: FontStyle.italic,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 20, height: 1, color: const Color(0xFFCFA968)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        cita,
                        style: t.labelMedium?.copyWith(
                          color: const Color(0xFF8C5A24),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    Container(width: 20, height: 1, color: const Color(0xFFCFA968)),
                  ],
                ),
              ],
            ),
          ),
          const Positioned(left: 0, right: 0, top: 0, child: _RolloPergamino()),
          const Positioned(left: 0, right: 0, bottom: 0, child: _RolloPergamino(invertido: true)),
        ],
      ),
    );
  }
}

class _RolloPergamino extends StatelessWidget {
  const _RolloPergamino({this.invertido = false});

  final bool invertido;

  @override
  Widget build(BuildContext context) {
    const borde = Color(0xFFC39C5B);
    return SizedBox(
      height: 16,
      child: Row(
        children: [
          Container(
            width: 9,
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFF9F713B),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Container(
              height: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: borde, width: 1),
                gradient: LinearGradient(
                  begin: invertido ? Alignment.bottomCenter : Alignment.topCenter,
                  end: invertido ? Alignment.topCenter : Alignment.bottomCenter,
                  colors: const [
                    Color(0xFFE7CC93),
                    Color(0xFFFFF4DA),
                    Color(0xFFD6B472),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6B4C23).withValues(alpha: 0.16),
                    blurRadius: 4,
                    offset: Offset(0, invertido ? -1 : 2),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 9,
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFF9F713B),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}
