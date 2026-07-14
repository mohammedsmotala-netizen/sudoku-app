import 'package:flutter/material.dart';

class NumberPad extends StatelessWidget {
  final Function(int number) onNumberTap;
  final VoidCallback onEraseTap;

  const NumberPad({
    super.key,
    required this.onNumberTap,
    required this.onEraseTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(9, (index) {
            int number = index + 1;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: ElevatedButton(
                  onPressed: () => onNumberTap(number),
                  child: Text(
                    number.toString(),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 120,
          child: ElevatedButton.icon(
            onPressed: onEraseTap,
            icon: const Icon(Icons.backspace_outlined),
            label: const Text('Erase'),
          ),
        ),
      ],
    );
  }
}
