import 'package:flutter/material.dart';

class MaternalCareGuideScreen extends StatelessWidget {
  const MaternalCareGuideScreen({super.key});

  static const _pink = Color(0xFFC2185B);
  static const _lightPink = Color(0xFFFFF1F5);
  static const _lightBlue = Color(0xFFEAF2FF);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFF8FA),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE91E63), Color(0xFF1976D2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(0xFFFFF1F5),
                  child: Icon(Icons.favorite, color: _pink, size: 30),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DO & DON’T',
                        style: TextStyle(
                          color: Color(0xFFFFF7FA),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Pregnancy and after-birth care for you and your baby',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _CareAdviceCard(
            title: 'While pregnant — DO',
            isDo: true,
            items: [
              'Attend antenatal appointments and ask your health worker questions.',
              'Take iron, folic acid, medicines, and vaccines only as advised by your clinic.',
              'Eat a variety of nourishing foods, drink safe water, rest, and follow advice about activity.',
              'Plan where to give birth and how to get help in an emergency.',
            ],
          ),
          const _CareAdviceCard(
            title: 'While pregnant — DON’T',
            isDo: false,
            items: [
              'Avoid alcohol, tobacco, vaping, and recreational drugs.',
              'Do not start or stop medicines or use herbal remedies without asking a qualified health worker.',
              'Do not ignore heavy bleeding, severe headache or blurred vision, convulsions, fever, or difficulty breathing; seek urgent care.',
            ],
          ),
          const _CareAdviceCard(
            title: 'After birth — DO',
            isDo: true,
            items: [
              'Attend postnatal checks for both mother and baby, and keep the child health card up to date.',
              'Ask for breastfeeding support; exclusive breastfeeding is generally recommended for the first 6 months unless your health worker advises otherwise.',
              'Place the baby on their back to sleep on a firm, flat, clear sleep surface.',
              'Keep clinic appointments for growth checks and immunisations.',
            ],
          ),
          const _CareAdviceCard(
            title: 'After birth — DON’T',
            isDo: false,
            items: [
              'For babies under 6 months, do not give water, herbs, or other feeds unless advised by a qualified health worker; give medicines only as prescribed.',
              'Do not put the baby to sleep on their stomach or with pillows, loose blankets, or toys in the sleep space.',
              'Never shake a baby. Seek urgent help for trouble breathing, fever, convulsions, or inability to feed.',
              'Seek urgent care for the mother for heavy bleeding, fever, severe headache, or difficulty breathing.',
            ],
          ),
          Card(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFF3B5CC)),
            ),
            child: Ink(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_lightPink, _lightBlue],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: _pink),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This is general information, not a diagnosis or a replacement for care from your clinic. Seek urgent medical care for danger signs.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CareAdviceCard extends StatelessWidget {
  final String title;
  final bool isDo;
  final List<String> items;

  const _CareAdviceCard({
    required this.title,
    required this.isDo,
    required this.items,
  });

  static const _pink = Color(0xFFC2185B);
  static const _blue = Color(0xFF1565C0);
  static const _lightPink = Color(0xFFFFF1F5);
  static const _lightBlue = Color(0xFFEAF2FF);

  @override
  Widget build(BuildContext context) {
    final accent = isDo ? _pink : _blue;
    final icon = isDo ? Icons.check_circle_outline : Icons.highlight_off;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFF3B5CC)),
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDo
                ? const [_lightPink, _lightBlue]
                : const [_lightBlue, _lightPink],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 18, color: accent),
                      const SizedBox(width: 10),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
