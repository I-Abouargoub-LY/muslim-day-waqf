import 'package:flutter/material.dart';
import '../../core/fiqh/inheritance_engine.dart';
import '../../core/fiqh/zakat_engine.dart';
import '../../theme/app_themes.dart';

class FiqhCalculatorsScreen extends StatefulWidget {
  final AstrolabePalette palette;
  const FiqhCalculatorsScreen({super.key, required this.palette});

  @override
  State<FiqhCalculatorsScreen> createState() => _FiqhCalculatorsScreenState();
}

class _FiqhCalculatorsScreenState extends State<FiqhCalculatorsScreen> {
  final _estateCtrl = TextEditingController(text: '12000');
  final _cashCtrl = TextEditingController(text: '50000');
  final _debtCtrl = TextEditingController(text: '0');
  final _goldPriceCtrl = TextEditingController(text: '450');

  bool _deceasedMale = true;
  bool _hasSpouse = true;
  bool _hasFather = true;
  bool _hasMother = true;
  int _sons = 0;
  int _daughters = 0;

  @override
  void dispose() {
    _estateCtrl.dispose();
    _cashCtrl.dispose();
    _debtCtrl.dispose();
    _goldPriceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final estate = double.tryParse(_estateCtrl.text) ?? 0;
    final inh = MalikiInheritanceEngine.calculate(
      estate,
      HeirsInput(
        deceasedIsMale: _deceasedMale,
        hasSpouse: _hasSpouse,
        hasFather: _hasFather,
        hasMother: _hasMother,
        sons: _sons,
        daughters: _daughters,
      ),
    );
    final zakat = MalikiZakatEngine.calculateMoneyAndTrade(
      cashAndSavingsLyd: double.tryParse(_cashCtrl.text) ?? 0,
      tradeInventoryLyd: 0,
      goldGrams24k: 0,
      liabilitiesDueLyd: double.tryParse(_debtCtrl.text) ?? 0,
      goldPricePerGramLyd: double.tryParse(_goldPriceCtrl.text) ?? 0,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card(
          p,
          title: 'حاسبة المواريث (المذهب المالكي — إرشادية)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _estateCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: p.textPrimary),
                decoration: const InputDecoration(labelText: 'صافي التركة (د.ل)'),
              ),
              Wrap(
                spacing: 6,
                children: [
                  FilterChip(label: const Text('المتوفى ذكر'), selected: _deceasedMale, onSelected: (v) => setState(() => _deceasedMale = v)),
                  FilterChip(label: const Text('زوج/ة'), selected: _hasSpouse, onSelected: (v) => setState(() => _hasSpouse = v)),
                  FilterChip(label: const Text('أب'), selected: _hasFather, onSelected: (v) => setState(() => _hasFather = v)),
                  FilterChip(label: const Text('أم'), selected: _hasMother, onSelected: (v) => setState(() => _hasMother = v)),
                ],
              ),
              Row(
                children: [
                  Text('أبناء: $_sons', style: TextStyle(color: p.textPrimary)),
                  IconButton(onPressed: () => setState(() => _sons = (_sons - 1).clamp(0, 20)), icon: const Icon(Icons.remove)),
                  IconButton(onPressed: () => setState(() => _sons++), icon: const Icon(Icons.add)),
                  const SizedBox(width: 12),
                  Text('بنات: $_daughters', style: TextStyle(color: p.textPrimary)),
                  IconButton(onPressed: () => setState(() => _daughters = (_daughters - 1).clamp(0, 20)), icon: const Icon(Icons.remove)),
                  IconButton(onPressed: () => setState(() => _daughters++), icon: const Icon(Icons.add)),
                ],
              ),
              if (inh.isUmariyyatan)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('✓ تم تطبيق قاعدة العمريتين (المذهب المالكي).', style: TextStyle(color: p.qiblaLock, fontWeight: FontWeight.bold)),
                ),
              for (final s in inh.shares)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.labelAr, style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold)),
                  subtitle: Text('${s.exactFraction} — ${s.ruleNoteAr}', style: TextStyle(color: p.engraving, fontSize: 11)),
                  trailing: Text('${s.amount.toStringAsFixed(2)} د.ل', style: TextStyle(color: p.accent, fontWeight: FontWeight.bold)),
                ),
              const SizedBox(height: 6),
              Text(inh.noteAr, style: TextStyle(color: p.engraving, fontSize: 11)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _card(
          p,
          title: 'حاسبة الزكاة بالدينار الليبي',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(controller: _cashCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), style: TextStyle(color: p.textPrimary), decoration: const InputDecoration(labelText: 'النقد والمدخرات (د.ل)')),
              TextField(controller: _debtCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), style: TextStyle(color: p.textPrimary), decoration: const InputDecoration(labelText: 'الديون المستحقة حالاً (د.ل)')),
              TextField(controller: _goldPriceCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), style: TextStyle(color: p.textPrimary), decoration: const InputDecoration(labelText: 'سعر غرام الذهب عيار 24 (د.ل)')),
              const SizedBox(height: 12),
              Text('النصاب (85غ ذهب): ${zakat.nisabLyd.toStringAsFixed(0)} د.ل', style: TextStyle(color: p.engraving)),
              const SizedBox(height: 4),
              Text(
                zakat.isDue ? 'الزكاة الواجبة (2.5%): ${zakat.zakatDueLyd.toStringAsFixed(2)} د.ل' : 'لا زكاة — الصافي دون النصاب',
                style: TextStyle(color: zakat.isDue ? p.accent : p.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(AstrolabePalette p, {required String title, required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.bgSecondary,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.engraving.withOpacity(0.28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: p.accent, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            child,
          ],
        ),
      );
}
