import 'package:flutter/material.dart';
import 'package:to_do_app/core/constants/app_layout.dart';

class ResponsiveForm extends StatelessWidget {
  final Widget header;
  final List<Widget> firstColumn;
  final List<Widget> secondColumn;
  final List<Widget> actions;

  const ResponsiveForm({
    super.key,
    required this.header,
    required this.firstColumn,
    required this.secondColumn,
    required this.actions,
  });

  static const double _gap = 24;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.formMaxWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= AppLayout.wideForm;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: 16),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _column(firstColumn)),
                      const SizedBox(width: _gap),
                      Expanded(child: _column(secondColumn)),
                    ],
                  )
                else ...[
                  ...firstColumn,
                  const SizedBox(height: 16),
                  ...secondColumn,
                ],
                const SizedBox(height: 36),
                if (isWide)
                  Row(
                    children: [
                      for (int i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: _gap),
                        Expanded(child: actions[i]),
                      ],
                    ],
                  )
                else
                  for (int i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    actions[i],
                  ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
}