import 'package:flutter/material.dart';
import '../l10n.dart';
import '../main.dart';
import '../data/content.dart';
import 'live_translate.dart';
import 'academy.dart';
import 'practice.dart';
import 'conversation.dart';
import 'vocabulary.dart';
import 'progress.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final pages = [
      const HomeTab(),
      const LiveTranslateScreen(),
      const AcademyScreen(),
      const PracticeScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: const Color(0xFF0D2148),
        indicatorColor: const Color(0xFF1E6FE8),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home), label: l.t('home')),
          NavigationDestination(icon: const Icon(Icons.videocam), label: l.t('translate')),
          NavigationDestination(icon: const Icon(Icons.school), label: l.t('learn')),
          NavigationDestination(icon: const Icon(Icons.fitness_center), label: l.t('practice')),
          NavigationDestination(icon: const Icon(Icons.settings), label: l.t('settings')),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final s = settings;
    return SafeArea(
      child: AnimatedBuilder(
        animation: s,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(l.t('welcome'),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF12234D),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                const Icon(Icons.offline_bolt, color: Color(0xFF39D0E8), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('${l.t('supportedLanguage')} · ${l.t('onDevice')}',
                      style: TextStyle(fontSize: 12.5, color: Colors.white.withValues(alpha: 0.85))),
                ),
              ]),
            ),
            const SizedBox(height: 20),
            _bigAction(context, Icons.videocam, l.t('startLive'), () {
              Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute(builder: (_) => const LiveTranslateScreen()));
            }),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _smallAction(context, Icons.school, l.t('learnSigns'), const AcademyScreen())),
              const SizedBox(width: 12),
              Expanded(child: _smallAction(context, Icons.fitness_center, l.t('practiceSkills'), const PracticeScreen())),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _smallAction(context, Icons.forum, l.t('conversationMode'), const ConversationScreen())),
              const SizedBox(width: 12),
              Expanded(child: _smallAction(context, Icons.bookmark, l.t('savedSigns'), const VocabularyScreen(savedOnly: true))),
            ]),
            const SizedBox(height: 20),
            _progressCard(context, l),
            const SizedBox(height: 20),
            Text(l.t('recentActivity'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
            const SizedBox(height: 8),
            if (s.recentActivity.isEmpty)
              Text(l.t('noRecent'), style: TextStyle(color: Colors.white.withValues(alpha: 0.6)))
            else
              ...s.recentActivity.take(6).map((a) {
                final parts = a.split(':');
                final key = parts.length > 1 ? parts[1] : '';
                final info = signByKey(key);
                final isLearn = parts[0] == 'learned';
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(isLearn ? Icons.check_circle : Icons.back_hand,
                      color: const Color(0xFF39D0E8), size: 20),
                  title: Text(
                    '${isLearn ? l.t('learned') : l.t('recognized')}: ${info?.arabic ?? key} ${info != null ? '(${L10n.of(context).isAr ? info.nameAr : info.nameEn})' : ''}',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _bigAction(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(colors: [Color(0xFF1E6FE8), Color(0xFF2FA8E0)]),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
          child: Row(children: [
            Icon(icon, size: 34, color: Colors.white),
            const SizedBox(width: 16),
            Expanded(
                child: Text(label,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white))),
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 18),
          ]),
        ),
      ),
    );
  }

  Widget _smallAction(BuildContext context, IconData icon, String label, Widget page) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context, rootNavigator: true)
            .push(MaterialPageRoute(builder: (_) => page)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Icon(icon, size: 30, color: const Color(0xFF39D0E8)),
            const SizedBox(height: 10),
            Text(label, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }

  Widget _progressCard(BuildContext context, L10n l) {
    final s = settings;
    final total = signInfos.length;
    final learned = s.learnedSigns.length;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context, rootNavigator: true)
            .push(MaterialPageRoute(builder: (_) => const ProgressScreen())),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.t('learningProgress'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: total == 0 ? 0 : learned / total,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
              backgroundColor: Colors.white12,
              color: const Color(0xFF39D0E8),
            ),
            const SizedBox(height: 8),
            Text('$learned / $total ${l.t('signsLearned')}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
          ]),
        ),
      ),
    );
  }
}
