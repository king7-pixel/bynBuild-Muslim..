import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const IstaghfirApp());

class IstaghfirApp extends StatelessWidget {
  const IstaghfirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'استغفر',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F70)),
      ),
      home: const DhikrPage(),
    );
  }
}

class DhikrPage extends StatefulWidget {
  const DhikrPage({super.key});

  @override
  State<DhikrPage> createState() => _DhikrPageState();
}

class _DhikrPageState extends State<DhikrPage> {
  static const green = Color(0xFF087F70);
  static const darkGreen = Color(0xFF164B43);
  static const gold = Color(0xFFC49A4A);
  static const phrases = [
    'الحمد لله',
    'سبحان الله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله',
  ];

  int count = 0, total = 0, target = 100, phraseIndex = 0;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      count = prefs.getInt('count') ?? 0;
      total = prefs.getInt('total') ?? 0;
      target = prefs.getInt('target') ?? 100;
      loaded = true;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('count', count);
    await prefs.setInt('total', total);
    await prefs.setInt('target', target);
  }

  void _tap() {
    setState(() {
      count++;
      total++;
      phraseIndex = (phraseIndex + 1) % phrases.length;
    });
    _save();
  }

  Future<void> _reset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفير العداد'),
        content: const Text('هل تريد تصفير عداد الجلسة الحالية؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('تصفير')),
        ],
      ),
    );
    if (confirm == true) {
      setState(() {
        count = 0;
        phraseIndex = 0;
      });
      _save();
    }
  }

  Future<void> _setTarget(int value) async {
    setState(() => target = value);
    _save();
  }

  void _about() {
    showAboutDialog(
      context: context,
      applicationName: 'استغفر',
      applicationVersion: '1.2',
      applicationLegalese: 'تطوير وبرمجة BSHAR',
      children: const [
        Text('تطبيق بسيط يساعدك على متابعة الأذكار والاستغفار.'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = (count / target).clamp(0.0, 1.0);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F8F6),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF4F8F6),
          centerTitle: true,
          title: const Text('استغفر', style: TextStyle(fontWeight: FontWeight.bold, color: darkGreen, fontSize: 24)),
          actions: [
            IconButton(
              onPressed: _about,
              tooltip: 'عن التطبيق',
              icon: const Icon(Icons.info_outline_rounded, color: green),
            ),
          ],
        ),
        body: SafeArea(
          child: !loaded
              ? const Center(child: CircularProgressIndicator(color: green))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(22, 10, 22, 18),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE5F1EC), Color(0xFFF8F4E9)],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFD6E7DF)),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.mosque_rounded, size: 42, color: green),
                          SizedBox(height: 9),
                          Text(
                            '﴿ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ ﴾',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 18, color: darkGreen, height: 1.7),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(begin: const Offset(0, .15), end: Offset.zero).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Container(
                        key: ValueKey(phraseIndex),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5F1EC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFBBD8CC)),
                        ),
                        child: Text(
                          phrases[phraseIndex],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: darkGreen),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    Center(
                      child: GestureDetector(
                        onTap: _tap,
                        child: Container(
                          width: 238,
                          height: 238,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: green, width: 7),
                            boxShadow: [
                              BoxShadow(color: green.withValues(alpha: .14), blurRadius: 24, spreadRadius: 3),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('عدد التسبيحات', style: TextStyle(color: Colors.black54, fontSize: 16)),
                              const SizedBox(height: 7),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 160),
                                transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                                child: Text(
                                  '$count',
                                  key: ValueKey(count),
                                  style: const TextStyle(fontSize: 65, fontWeight: FontWeight.bold, color: green),
                                ),
                              ),
                              const Icon(Icons.touch_app_rounded, color: green, size: 26),
                              const Text('اضغط للتسبيح', style: TextStyle(color: Colors.black54, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    Row(
                      children: [
                        const Text('هدف الجلسة', style: TextStyle(color: darkGreen, fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Text('$count / $target', style: const TextStyle(color: green, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 9),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 9,
                        backgroundColor: const Color(0xFFDCE9E3),
                        valueColor: const AlwaysStoppedAnimation(green),
                      ),
                    ),
                    const SizedBox(height: 13),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      children: [33, 99, 100, 500, 1000].map((value) => ChoiceChip(
                        label: Text('$value'),
                        selected: target == value,
                        onSelected: (_) => _setTarget(value),
                        selectedColor: const Color(0xFFCDE5DA),
                        labelStyle: TextStyle(color: target == value ? darkGreen : Colors.black87),
                      )).toList(),
                    ),
                    const SizedBox(height: 17),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.auto_awesome_rounded,
                            title: 'إجمالي الأذكار',
                            value: '$total',
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _reset,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('تصفير الجلسة'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: green,
                              side: const BorderSide(color: green),
                              padding: const EdgeInsets.symmetric(vertical: 17),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'اللهم أعنّا على ذكرك وشكرك وحسن عبادتك',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF66847D), fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    const Center(
                      child: Text(
                        'تطوير وبرمجة BSHAR',
                        style: TextStyle(color: Color(0xFF82958E), fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title, value;
  const _InfoCard({required this.icon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F1EC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD1E4DA)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF087F70), size: 23),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.black54, fontSize: 11)),
                Text(value, style: const TextStyle(color: Color(0xFF164B43), fontSize: 19, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
