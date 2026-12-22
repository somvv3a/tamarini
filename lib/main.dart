import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'backend.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Backend.init();
  runApp(const TamariniApp());
}

class Exercise {
  final String name;
  final int sets;
  final int reps;
  final int rest;
  final IconData icon;
  Exercise(this.name, this.sets, this.reps, this.rest, this.icon);
}

class Plan {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final List<Exercise> exercises;
  Plan(this.title, this.subtitle, this.color, this.icon, this.exercises);
}

final List<Plan> kPlans = [
  Plan('يوم الدفع', 'صدر · كتف · ترايسبس', P.amber, Icons.fitness_center_rounded, [
    Exercise('بنش برس بار', 4, 10, 90, Icons.horizontal_rule_rounded),
    Exercise('دمبل ضغط مائل', 3, 12, 75, Icons.fitness_center_rounded),
    Exercise('تفتيح كابل', 3, 15, 60, Icons.waves_rounded),
    Exercise('كتف أمامي بالدمبل', 3, 12, 60, Icons.sports_gymnastics_rounded),
    Exercise('ترايسبس بالحبل', 3, 15, 45, Icons.cable_rounded),
  ]),
  Plan('يوم السحب', 'ظهر · بايسبس', P.blue, Icons.sports_martial_arts_rounded, [
    Exercise('عقلة واسعة', 4, 8, 90, Icons.sports_gymnastics_rounded),
    Exercise('سحب أرضي', 4, 10, 75, Icons.horizontal_rule_rounded),
    Exercise('تجديف بالبار', 3, 12, 75, Icons.fitness_center_rounded),
    Exercise('بايسبس بار', 3, 12, 60, Icons.sports_martial_arts_rounded),
  ]),
  Plan('يوم الأرجل', 'أرجل · بطن', P.pink, Icons.directions_run_rounded, [
    Exercise('سكوات', 4, 10, 120, Icons.airline_seat_legroom_extra_rounded),
    Exercise('رفعة رومانية', 3, 12, 90, Icons.horizontal_rule_rounded),
    Exercise('دفع أرجل', 3, 15, 75, Icons.fitness_center_rounded),
    Exercise('سمانة واقف', 4, 20, 45, Icons.directions_walk_rounded),
  ]),
];

class TamariniApp extends StatelessWidget {
  const TamariniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تمريني',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(P.amber),
      initialRoute: '/',
      routes: {
        '/': (_) => const PlansScreen(),
        '/plan': (_) => const PlanScreen(),
        '/session': (_) => const SessionScreen(),
      },
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    );
  }
}

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  int done = 0;

  @override
  void initState() {
    super.initState();
    Backend.load('tamarini').then((d) {
      if (mounted) setState(() => done = (d?['sessions'] as num?)?.toInt() ?? 3);
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('تمريني', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                      Text('الأسبوع ده: $done تمرينات', style: const TextStyle(color: P.muted, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: P.amber.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12), border: Border.all(color: P.amber.withValues(alpha: 0.4))),
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded, size: 16, color: P.amber),
                      const SizedBox(width: 5),
                      Text('$done', style: const TextStyle(fontWeight: FontWeight.w800, color: P.amber)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (i) {
                  final d = now.subtract(Duration(days: 6 - i));
                  final active = i < done.clamp(0, 7);
                  const names = ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'];
                  return Column(
                    children: [
                      Text(names[d.weekday % 7], style: const TextStyle(color: P.muted, fontSize: 11)),
                      const SizedBox(height: 6),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active ? P.amber : P.bg,
                          border: Border.all(color: active ? P.amber : P.line),
                        ),
                        child: Icon(active ? Icons.check_rounded : Icons.remove_rounded, size: 16, color: active ? const Color(0xFF06101C) : P.muted),
                      ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
            const Text('خطط التمرين', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            ...kPlans.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pushNamed('/plan'),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: P.panel,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: P.line),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(color: p.color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(14)),
                            child: Icon(p.icon, color: p.color),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                Text('${p.subtitle} · ${p.exercises.length} تمارين', style: const TextStyle(color: P.muted, fontSize: 12)),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: P.muted),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = kPlans.first;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: P.bg,
        title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w800)),
        leading: IconButton(icon: const Icon(Icons.arrow_forward_rounded), onPressed: () => Navigator.of(context).maybePop()),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        children: [
          Panel(
            child: Row(
              children: [
                Expanded(child: _stat('التمارين', '${p.exercises.length}', P.amber)),
                Expanded(child: _stat('المجموعات', '${p.exercises.fold(0, (s, e) => s + e.sets)}', P.blue)),
                Expanded(child: _stat('الوقت', '45 د', P.pink)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...p.exercises.asMap().entries.map((entry) {
            final i = entry.key;
            final e = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Panel(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: P.amber.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
                      alignment: Alignment.center,
                      child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800, color: P.amber)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          Text('${e.sets} مجموعات × ${e.reps} تكرار · راحة ${e.rest} ث', style: const TextStyle(color: P.muted, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.play_circle_outline_rounded, color: P.muted),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: P.amber, foregroundColor: const Color(0xFF06101C), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: () => Navigator.of(context).pushNamed('/session'),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('ابدأ التمرين', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String k, String v, Color c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(k, style: const TextStyle(color: P.muted, fontSize: 11)),
        const SizedBox(height: 3),
        Text(v, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: c)),
      ],
    );
  }
}

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  int index = 0;
  int set = 1;
  int rest = 0;
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _startRest(int seconds) {
    _t?.cancel();
    setState(() => rest = seconds);
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (rest <= 1) {
        t.cancel();
        setState(() => rest = 0);
      } else {
        setState(() => rest--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = kPlans.first.exercises[index];
    final totalSets = kPlans.first.exercises.fold(0, (s, x) => s + x.sets);
    final doneSets = kPlans.first.exercises.take(index).fold(0, (s, x) => s + x.sets) + set - 1;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: P.bg,
        title: const Text('الجلسة', style: TextStyle(fontWeight: FontWeight.w800)),
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(context).maybePop()),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: totalSets == 0 ? 0 : doneSets / totalSets,
              minHeight: 8,
              backgroundColor: P.panel,
              valueColor: const AlwaysStoppedAnimation<Color>(P.amber),
            ),
          ),
          const SizedBox(height: 8),
          Text('$doneSets من $totalSets مجموعة', style: const TextStyle(color: P.muted, fontSize: 12)),
          const SizedBox(height: 18),
          Panel(
            padding: const EdgeInsets.all(22),
            accent: P.amber.withValues(alpha: 0.4),
            child: Column(
              children: [
                Icon(e.icon, size: 34, color: P.amber),
                const SizedBox(height: 10),
                Text(e.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text('المجموعة $set من ${e.sets} · ${e.reps} تكرار', style: const TextStyle(color: P.muted, fontSize: 13)),
                const SizedBox(height: 20),
                SizedBox(
                  width: 150,
                  height: 150,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 150,
                        height: 150,
                        child: CircularProgressIndicator(
                          value: rest == 0 ? 1 : rest / e.rest,
                          strokeWidth: 9,
                          backgroundColor: P.bg,
                          valueColor: AlwaysStoppedAnimation<Color>(rest == 0 ? P.teal : P.amber),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(rest == 0 ? 'جاهز' : '$rest', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                          Text(rest == 0 ? 'اضغط خلصت' : 'ثانية راحة', style: const TextStyle(color: P.muted, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: P.teal, foregroundColor: const Color(0xFF06101C), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: () {
                if (set < e.sets) {
                  setState(() => set++);
                  _startRest(e.rest);
                } else if (index < kPlans.first.exercises.length - 1) {
                  setState(() {
                    index++;
                    set = 1;
                  });
                  _startRest(e.rest);
                } else {
                  _finish();
                }
              },
              child: const Text('خلصت المجموعة', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(foregroundColor: P.text, side: const BorderSide(color: P.line), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: () {
                if (index < kPlans.first.exercises.length - 1) {
                  setState(() {
                    index++;
                    set = 1;
                    rest = 0;
                  });
                }
              },
              child: const Text('تخطي التمرين', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finish() async {
    final cur = await Backend.load('tamarini');
    final v = ((cur?['sessions'] as num?)?.toInt() ?? 3) + 1;
    await Backend.save('tamarini', {'sessions': v});
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: P.panel,
        title: const Text('خلصت التمرين 💪', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('سجلنا الجلسة في الأسبوع.', style: TextStyle(color: P.muted)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('تمام', style: TextStyle(color: P.teal, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
