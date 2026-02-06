import 'package:flutter/material.dart';

class AppColors {
  static const Color seed = Color(0xFFFF4500); // orangered
  static const Color bgTop = Color(0xFF121212); // near-black
  static const Color bgBottom = Color(0xFF000000); // black
  static const Color accent = Color(0xFFFF4500); // orangered
}

class GradientScaffold extends StatelessWidget {
  const GradientScaffold({super.key, required this.title, required this.body, this.bottomNavigationBar, this.actions});

  final String title;
  final Widget body;
  final Widget? bottomNavigationBar;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgTop, AppColors.bgBottom],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(title),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: actions,
        ),
        body: body,
        bottomNavigationBar: bottomNavigationBar,
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.title, required this.value, this.subtitle, this.progress, this.footer});

  final String title;
  final String value;
  final String? subtitle;
  final double? progress; // 0..1
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Card(
      color: Colors.white.withOpacity(0.06),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: color.withOpacity(0.9))),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white)),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, style: TextStyle(color: color.withOpacity(0.8))),
            ],
            if (progress != null) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress!.clamp(0.0, 1.0),
                  minHeight: 10,
                  backgroundColor: Colors.white.withOpacity(0.12),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
              ),
            ],
            if (footer != null) ...[
              const SizedBox(height: 12),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

