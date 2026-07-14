import 'package:flutter/material.dart';

class NumberPad extends StatelessWidget {
  final Function(int number) onNumberTap;

  const NumberPad({
    super.key,
    required this.onNumberTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 6.0;
        // Square buttons sized so five fit per row, capped so the pad
        // doesn't eat the whole screen on wide displays.
        double size = (constraints.maxWidth - spacing * 4) / 5;
        if (size > 64) size = 64;

        return Wrap(
          alignment: WrapAlignment.center,
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(9, (index) {
            final number = index + 1;
            return SizedBox(
              width: size,
              height: size,
              child: ElevatedButton(
                onPressed: () => onNumberTap(number),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Center(
                  child: Text(
                    number.toString(),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
