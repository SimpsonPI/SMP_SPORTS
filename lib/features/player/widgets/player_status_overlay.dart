import 'package:flutter/material.dart';

/// Mostra o indicador de volume ou de brilho no centro do vÃ­deo
/// enquanto o usuÃ¡rio desliza o dedo. Se nenhum estiver ativo,
/// devolve um widget vazio (nÃ£o ocupa espaÃ§o no Stack).
class PlayerStatusOverlay extends StatelessWidget {
  final bool showVolume;
  final bool showBrightness;
  final double volume;
  final double brightness;

  const PlayerStatusOverlay({
    super.key,
    required this.showVolume,
    required this.showBrightness,
    required this.volume,
    required this.brightness,
  });

  @override
  Widget build(BuildContext context) {
    if (!showVolume && !showBrightness) {
      return const SizedBox.shrink();
    }

    final isVolume = showVolume;
    final value = isVolume ? volume : brightness;
    final percent = (value * 100).toInt();
    final icon = isVolume ? Icons.volume_up : Icons.brightness_6;

    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xEE211A15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF262626)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF2D1B4E), size: 40),
            Text(
              '$percent%',
              style: const TextStyle(color: Color(0xFF2D1B4E), fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}



