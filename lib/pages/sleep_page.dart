import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SleepModel extends ChangeNotifier {
  final List<SleepEntry> _entries = [];
  double _averageSleepHours = 7.5;
  double _sleepQuality = 85.0;
  int _deepSleepMinutes = 120;
  int _remSleepMinutes = 90;
  int _lightSleepMinutes = 300;

  List<SleepEntry> get entries => List.unmodifiable(_entries);
  double get averageSleepHours => _averageSleepHours;
  double get sleepQuality => _sleepQuality;
  int get deepSleepMinutes => _deepSleepMinutes;
  int get remSleepMinutes => _remSleepMinutes;
  int get lightSleepMinutes => _lightSleepMinutes;

  void addEntry(SleepEntry entry) {
    _entries.add(entry);
    _updateAverages();
    notifyListeners();
  }

  void _updateAverages() {
    if (_entries.isNotEmpty) {
      _averageSleepHours = _entries.fold(0.0, (sum, entry) => sum + entry.hours) / _entries.length;
      _sleepQuality = _entries.fold(0.0, (sum, entry) => sum + entry.quality) / _entries.length;
    }
  }

  double get sleepScore => (_sleepQuality * 0.7 + (_averageSleepHours / 8) * 30).clamp(0, 100);
}

class SleepEntry {
  final DateTime date;
  final double hours;
  final double quality; // 0-100
  final int deepSleepMinutes;
  final int remSleepMinutes;
  final int lightSleepMinutes;
  final String notes;

  SleepEntry({
    required this.date,
    required this.hours,
    required this.quality,
    required this.deepSleepMinutes,
    required this.remSleepMinutes,
    required this.lightSleepMinutes,
    required this.notes,
  });
}

class SleepPage extends StatefulWidget {
  const SleepPage({super.key});

  @override
  State<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends State<SleepPage> with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  
  late Animation<double> _waveAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _waveController = AnimationController(duration: const Duration(seconds: 3), vsync: this);
    _pulseController = AnimationController(duration: const Duration(seconds: 2), vsync: this);
    _fadeController = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);
    
    _waveAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );
    
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _fadeController.forward();
    _waveController.repeat();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveController.dispose();
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _hapticFeedback() {
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Hero Sleep Score
          _buildSleepScoreCard(),
          
          const SizedBox(height: 20),
          
          // Sleep Stages
          _buildSleepStages(),
          
          const SizedBox(height: 20),
          
          // Sleep Trends
          _buildSleepTrends(),
          
          const SizedBox(height: 20),
          
          // Sleep Tools
          _buildSleepTools(),
          
          const SizedBox(height: 20),
          
          // Sleep Tips
          _buildSleepTips(),
          
          const SizedBox(height: 20),
          
          // Bedtime Routine
          _buildBedtimeRoutine(),
        ],
      ),
    );
  }

  Widget _buildSleepScoreCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.indigo.withOpacity(0.8),
              Colors.purple.withOpacity(0.6),
              Colors.deepPurple.withOpacity(0.4),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.indigo.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Animated Sleep Icon
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(0.2),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.bedtime,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 20),
            
            // Sleep Score
            Text(
              '85',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Text(
              'Sleep Score',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Sleep Duration
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSleepMetric('Last Night', '7h 32m', Icons.access_time),
                _buildSleepMetric('Average', '7h 45m', Icons.trending_up),
                _buildSleepMetric('Quality', '85%', Icons.star),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSleepMetric(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildSleepStages() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sleep Stages',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          // Sleep Wave Visualization
          Container(
            height: 100,
            child: CustomPaint(
              painter: SleepWavePainter(_waveAnimation.value),
              size: const Size(double.infinity, 100),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Sleep Stage Bars
          Row(
            children: [
              Expanded(child: _buildSleepStageBar('Deep', 120, Colors.blue, '2h')),
              const SizedBox(width: 8),
              Expanded(child: _buildSleepStageBar('REM', 90, Colors.green, '1h 30m')),
              const SizedBox(width: 8),
              Expanded(child: _buildSleepStageBar('Light', 300, Colors.orange, '5h')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSleepStageBar(String stage, int minutes, Color color, String duration) {
    return Column(
      children: [
        Container(
          height: 60,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                color.withOpacity(0.8),
                color.withOpacity(0.4),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          stage,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        Text(
          duration,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildSleepTrends() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.teal.withOpacity(0.8),
            Colors.cyan.withOpacity(0.6),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Sleep Trends',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          // Trend Chart
          Container(
            height: 120,
            child: CustomPaint(
              painter: SleepTrendPainter(),
              size: const Size(double.infinity, 120),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Trend Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTrendStat('Best Night', '8h 15m', Colors.green),
              _buildTrendStat('Average', '7h 45m', Colors.blue),
              _buildTrendStat('Consistency', '92%', Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSleepTools() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sleep Tools',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(child: _buildSleepTool('White Noise', Icons.volume_up, Colors.blue)),
              const SizedBox(width: 12),
              Expanded(child: _buildSleepTool('Meditation', Icons.self_improvement, Colors.purple)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildSleepTool('Sleep Timer', Icons.timer, Colors.orange)),
              const SizedBox(width: 12),
              Expanded(child: _buildSleepTool('Dream Journal', Icons.book, Colors.green)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSleepTool(String name, IconData icon, Color color) {
    return GestureDetector(
      onTap: () {
        _hapticFeedback();
        _openSleepTool(name);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.8), color.withOpacity(0.6)],
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSleepTips() {
    final tips = [
      'Keep your bedroom cool (65-68°F) for better sleep',
      'Avoid screens 1 hour before bedtime',
      'Establish a consistent sleep schedule',
      'Limit caffeine intake after 2 PM',
      'Create a relaxing bedtime routine',
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.amber.withOpacity(0.8),
            Colors.orange.withOpacity(0.6),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              const Text(
                'Sleep Tips',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...tips.map((tip) => _buildTipItem(tip)).toList(),
        ],
      ),
    );
  }

  Widget _buildTipItem(String tip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBedtimeRoutine() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.pink.withOpacity(0.8),
            Colors.purple.withOpacity(0.6),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bedtime Routine',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildRoutineStep('9:00 PM', 'Turn off screens', Icons.phone_android, true),
          _buildRoutineStep('9:15 PM', 'Light stretching', Icons.fitness_center, true),
          _buildRoutineStep('9:30 PM', 'Reading or meditation', Icons.book, false),
          _buildRoutineStep('10:00 PM', 'Prepare for bed', Icons.bedtime, false),
        ],
      ),
    );
  }

  Widget _buildRoutineStep(String time, String activity, IconData icon, bool completed) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: completed ? Colors.white.withOpacity(0.2) : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: completed ? Colors.white.withOpacity(0.3) : Colors.white.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: completed ? Colors.white : Colors.white.withOpacity(0.5),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    color: completed ? Colors.white : Colors.white.withOpacity(0.7),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  activity,
                  style: TextStyle(
                    color: completed ? Colors.white.withOpacity(0.9) : Colors.white.withOpacity(0.5),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          if (completed)
            const Icon(Icons.check_circle, color: Colors.green, size: 20),
        ],
      ),
    );
  }

  void _openSleepTool(String tool) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🌙 Opening $tool...'),
        backgroundColor: Colors.indigo,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class SleepWavePainter extends CustomPainter {
  final double animationValue;
  
  SleepWavePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    final waveHeight = 20.0;
    final waveLength = size.width / 4;
    
    path.moveTo(0, size.height * 0.5);
    
    for (double x = 0; x <= size.width; x += 1) {
      final y = size.height * 0.5 + 
          waveHeight * math.sin((x / waveLength) * 2 * math.pi + animationValue * 2 * math.pi);
      path.lineTo(x, y);
    }
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(SleepWavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

class SleepTrendPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    final points = [0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];
    
    for (int i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final y = size.height * (1 - points[i]);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    
    canvas.drawPath(path, paint);
    
    // Draw data points
    final pointPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    for (int i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final y = size.height * (1 - points[i]);
      canvas.drawCircle(Offset(x, y), 3, pointPaint);
    }
  }

  @override
  bool shouldRepaint(SleepTrendPainter oldDelegate) => false;
}

