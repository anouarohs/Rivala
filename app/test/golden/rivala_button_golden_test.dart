import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/rivala_button.dart';

import '../helpers/load_fonts.dart';

void main() {
  setUpAll(loadRivalaFonts);

  // S110 — the canonical button, every variant × state on one plate.
  testWidgets('RivalaButton variants', skip: !Platform.isWindows,
      (tester) async {
    tester.view.physicalSize = const Size(440, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Widget row(String tag, Widget b) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: b,
        );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF050E12),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    row('primary',
                        RivalaButton(label: 'ENTER THE ARENA', onPressed: () {},
                            leadingIcon: Icons.bolt_rounded)),
                    row(
                        'gold',
                        RivalaButton(
                          label: 'CLAIM 500 COINS',
                          onPressed: () {},
                          tone: AppColors.goldBrand,
                          trailingIcon: Icons.arrow_forward_rounded,
                        )),
                    row('secondary',
                        RivalaButton(label: 'MAYBE LATER', onPressed: () {},
                            variant: RivalaButtonVariant.secondary)),
                    row('outline',
                        RivalaButton(label: 'FOLLOW TIPSTER', onPressed: () {},
                            variant: RivalaButtonVariant.outline)),
                    row('ghost',
                        RivalaButton(label: 'Skip', onPressed: () {},
                            variant: RivalaButtonVariant.ghost)),
                    row('danger',
                        RivalaButton(label: 'LEAVE ROOM', onPressed: () {},
                            variant: RivalaButtonVariant.danger)),
                    row('loading',
                        const RivalaButton(label: '...', onPressed: null,
                            isLoading: true)),
                    row('disabled',
                        const RivalaButton(label: 'LOCKED', onPressed: null)),
                    // Sizes, inline (not expanded).
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RivalaButton(
                            label: 'LG',
                            onPressed: () {},
                            expand: false),
                        RivalaButton(
                            label: 'MD',
                            onPressed: () {},
                            expand: false,
                            size: RivalaButtonSize.medium),
                        RivalaButton(
                            label: 'SM',
                            onPressed: () {},
                            expand: false,
                            size: RivalaButtonSize.small),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(Column).first,
      matchesGoldenFile('goldens/rivala_button.png'),
    );
  });
}
