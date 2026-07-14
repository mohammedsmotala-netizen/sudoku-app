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
        // Square buttons: five per row from the available width, but never
        // taller than a slice of the screen so the grid keeps its room on
        // short screens and buttons grow on tablets.
        // Each button carries spacing/2 padding on every side, so a row of
        // five occupies 5 * (size + spacing).
        final fromWidth = (constraints.maxWidth - spacing * 5) / 5;
        final fromHeight = MediaQuery.sizeOf(context).height * 0.08;
        final size = fromWidth < fromHeight ? fromWidth : fromHeight;

        Widget button(int number) => Padding(
              padding: const EdgeInsets.all(spacing / 2),
              child: SizedBox(
                width: size,
                height: size,
                child: ElevatedButton(
                  onPressed: () => onNumberTap(number),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(size * 0.16),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      number.toString(),
                      style: TextStyle(
                        fontSize: size * 0.45,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [for (var n = 1; n <= 5; n++) button(n)],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [for (var n = 6; n <= 9; n++) button(n)],
            ),
          ],
        );
      },
    );
  }
}
