import 'package:material_ui/material_ui.dart';

import '../models/gempa.dart';

class PetaGempa extends StatelessWidget {
  const PetaGempa({
    super.key,
    required this.data,
    required this.contoh,
    required this.onDetail,
  });

  final List<Gempa> data;
  final bool contoh;
  final ValueChanged<Gempa> onDetail;

  @override
  Widget build(BuildContext context) {
    final terbaru = data.first;
    const gold = Color(0xffffbd72);
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 760;
        final info = Padding(
          padding: EdgeInsets.all(narrow ? 22 : 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'GEMPA TERBARU',
                    style: TextStyle(
                      color: Color(0xff85e7db),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.6,
                      fontSize: 12,
                    ),
                  ),
                  if (contoh)
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color(0xff47392c),
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        child: Text(
                          'Data contoh',
                          style: TextStyle(color: gold, fontSize: 12),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'M ${terbaru.magnitudo.toStringAsFixed(1)}',
                semanticsLabel: 'Magnitudo ${terbaru.magnitudo}',
                style: TextStyle(
                  color: gold,
                  fontSize: narrow ? 44 : 56,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  letterSpacing: -1.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                terbaru.wilayah,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 23,
                  height: 1.22,
                ),
              ),
              const SizedBox(height: 14),
              for (final (icon, label) in [
                (Icons.schedule_rounded, terbaru.waktu),
                (
                  Icons.vertical_align_bottom_rounded,
                  'Kedalaman ${terbaru.jarak}',
                ),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(icon, color: const Color(0xffacc4db), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(color: Color(0xffd2e3f3)),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => onDetail(terbaru),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xff102840),
                ),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                label: const Text('Lihat detail'),
              ),
            ],
          ),
        );
        final map = AspectRatio(
          aspectRatio: 56 / 26,
          child: LayoutBuilder(
            builder: (context, size) {
              // Peta Natural Earth berproyeksi linier, 90–146° BT dan 10° LU–16° LS.
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/indonesia.png',
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                  ),
                  for (final g in data.reversed)
                    if (g.bujur >= 90 &&
                        g.bujur <= 146 &&
                        g.lintang >= -16 &&
                        g.lintang <= 10)
                      Positioned(
                        left: (g.bujur - 90) / 56 * size.maxWidth - 22,
                        top: (10 - g.lintang) / 26 * size.maxHeight - 22,
                        child: IconButton(
                          tooltip: '${g.wilayah} · M ${g.magnitudo}',
                          onPressed: () => onDetail(g),
                          icon: _marker(g == terbaru),
                          constraints: const BoxConstraints.tightFor(
                            width: 44,
                            height: 44,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                ],
              );
            },
          ),
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xff102640), Color(0xff0c354c)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: narrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [info, map],
                )
              : Row(
                  children: [
                    Expanded(flex: 4, child: info),
                    Expanded(flex: 6, child: map),
                  ],
                ),
        );
      },
    );
  }

  Widget _marker(bool latest) => Container(
    width: latest ? 16 : 10,
    height: latest ? 16 : 10,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: latest ? const Color(0xffff833f) : const Color(0xff67e2d5),
      border: Border.all(color: Colors.white, width: latest ? 2 : 1),
      boxShadow: latest
          ? const [
              BoxShadow(color: Color(0x55ff9944), spreadRadius: 9),
              BoxShadow(color: Color(0x33ff9944), spreadRadius: 18),
              BoxShadow(color: Color(0x22ff9944), spreadRadius: 28),
            ]
          : null,
    ),
  );
}
