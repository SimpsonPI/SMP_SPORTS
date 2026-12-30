import 'package:flutter/material.dart';

/// Pop-up compacto de volume (estilo player de vÃ­deo).
/// Gerencia seu prÃ³prio estado interno e avisa o pai via [onChanged].
class PlayerVolumeDialog extends StatefulWidget {
  final double initialVolume;
  final ValueChanged<double> onChanged;

  const PlayerVolumeDialog({
    super.key,
    required this.initialVolume,
    required this.onChanged,
  });

  @override
  State<PlayerVolumeDialog> createState() => _PlayerVolumeDialogState();
}

class _PlayerVolumeDialogState extends State<PlayerVolumeDialog> {
  late double _volume;

  @override
  void initState() {
    super.initState();
    _volume = widget.initialVolume;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: 250,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF262626), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.volume_up, color: Color(0xFF2D1B4E), size: 32),
            const SizedBox(height: 10),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFF9C6ADE),
                thumbColor: const Color(0xFFB794F6),
                overlayColor: const Color(0xFFB794F6).withValues(alpha: 0.2),
              ),
              child: Focus(
                autofocus: true,
                child: Slider(
                  value: _volume,
                  min: 0.0,
                  max: 1.0,
                  onChanged: (val) {
                    setState(() => _volume = val);
                    widget.onChanged(val);
                  },
                ),
              ),
            ),
            Text(
              '${(_volume * 100).toInt()}%',
              style: const TextStyle(
                color: Color(0xFF2D1B4E),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}



