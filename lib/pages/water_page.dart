import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers.dart';

class WaterPage extends StatefulWidget {
  const WaterPage({super.key});

  @override
  State<WaterPage> createState() => _WaterPageState();
}

class _WaterPageState extends State<WaterPage> with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _fillController;
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  
  late Animation<double> _waveAnimation;
  late Animation<double> _fillAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;

  // Smart hydration tracking
  bool _smartReminders = true;
  double _hydrationScore = 85.0;
  int _dailyGoal = 2500;
  int _currentIntake = 1250;
  String _hydrationStatus = 'Good';
  double _bodyWeight = 70.0; // kg
  double _activityLevel = 1.5;
  int _temperature = 25; // Celsius

  @override
  void initState() {
    super.initState();
    
    _waveController = AnimationController(duration: const Duration(seconds: 3), vsync: this);
    _fillController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);
    _slideController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this);
    _pulseController = AnimationController(duration: const Duration(seconds: 2), vsync: this);
    _rotationController = AnimationController(duration: const Duration(seconds: 4), vsync: this);
    
    _waveAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );
    
    _fillAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeInOut),
    );
    
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.elasticOut));
    
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    
    _startAnimations();
    _calculateSmartGoal();
    _updateHydrationStatus();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _slideController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _fillController.forward();
    _waveController.repeat();
    _pulseController.repeat(reverse: true);
    _rotationController.repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _fillController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _hapticFeedback() {
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<WaterModel>();
    
    return SingleChildScrollView(
      child: Column(
        children: [
          // Smart Hydration Hero
          _buildSmartHydrationHero(model),
          
          const SizedBox(height: 20),
          
          // Hydration Intelligence
          _buildHydrationIntelligence(),
          
          const SizedBox(height: 20),
          
          // Smart Water Bottle
          _buildSmartWaterBottle(model),
          
          const SizedBox(height: 20),
          
          // Quick Hydration Actions
          _buildQuickHydrationActions(model),
          
          const SizedBox(height: 20),
          
          // Hydration Timeline
          _buildHydrationTimeline(),
          
          const SizedBox(height: 20),
          
          // Smart Reminders & Tips
          _buildSmartReminders(),
          
          const SizedBox(height: 20),
          
          // Hydration Analytics
          _buildHydrationAnalytics(),
        ],
      ),
    );
  }

  Widget _buildSmartHydrationHero(WaterModel model) {
    return FadeTransition(
      opacity: _fillAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.cyan.withOpacity(0.8),
                Colors.blue.withOpacity(0.6),
                Colors.indigo.withOpacity(0.4),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.cyan.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              // Hydration Score
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hydration Score',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      Text(
                        '${_hydrationScore.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseAnimation.value,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _getHydrationColor().withOpacity(0.8),
                            boxShadow: [
                              BoxShadow(
                                color: _getHydrationColor().withOpacity(0.3),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            _getHydrationIcon(),
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Progress Ring
              SizedBox(
                width: 200,
                height: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background Ring
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 8,
                        ),
                      ),
                    ),
                    // Progress Ring
                    SizedBox(
                      width: 180,
                      height: 180,
                      child: CircularProgressIndicator(
                        value: model.progress,
                        strokeWidth: 8,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    // Center Content
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
      children: [
                        Text(
                          '${(model.waterMlToday / 1000).toStringAsFixed(1)}L',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'of ${(model.dailyGoalMl / 1000).toStringAsFixed(1)}L',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                        Text(
                          _hydrationStatus,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Smart Insights
              _buildSmartInsights(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSmartInsights() {
    return Container(
          padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            _getInsightIcon(),
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _getInsightMessage(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHydrationIntelligence() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple.withOpacity(0.8),
            Colors.indigo.withOpacity(0.6),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hydration Intelligence',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          // Smart Goal Calculation
          Row(
            children: [
              Expanded(child: _buildIntelligenceCard('Body Weight', '${_bodyWeight.toStringAsFixed(0)} kg', Icons.monitor_weight, Colors.blue)),
              const SizedBox(width: 12),
              Expanded(child: _buildIntelligenceCard('Activity', '${(_activityLevel * 100).toStringAsFixed(0)}%', Icons.fitness_center, Colors.green)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildIntelligenceCard('Temperature', '${_temperature}°C', Icons.thermostat, Colors.orange)),
              const SizedBox(width: 12),
              Expanded(child: _buildIntelligenceCard('Smart Goal', '${(_dailyGoal / 1000).toStringAsFixed(1)}L', Icons.psychology, Colors.purple)),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Smart Recommendations
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb, color: Colors.yellow, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getSmartRecommendation(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntelligenceCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartWaterBottle(WaterModel model) {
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
            'Smart Water Bottle',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          // Animated Water Bottle
          Center(
            child: AnimatedBuilder(
              animation: _fillAnimation,
              builder: (context, child) {
                return Container(
                  width: 120,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 3),
                  ),
                  child: Stack(
                    children: [
                      // Water Fill
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: AnimatedBuilder(
                          animation: _waveAnimation,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: WaterBottlePainter(
                                fillLevel: model.progress * _fillAnimation.value,
                                waveOffset: _waveAnimation.value,
                              ),
                              size: const Size(120, 200),
                            );
                          },
                        ),
                      ),
                      // Bottle Cap
                      Positioned(
                        top: -10,
                        left: 40,
                        child: Container(
                          width: 40,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Quick Add Buttons
          Row(
            children: [
              Expanded(child: _buildWaterButton('250ml', Icons.local_drink, Colors.blue, () => _addWater(model, 250))),
              const SizedBox(width: 8),
              Expanded(child: _buildWaterButton('500ml', Icons.water_drop, Colors.cyan, () => _addWater(model, 500))),
              const SizedBox(width: 8),
              Expanded(child: _buildWaterButton('750ml', Icons.opacity, Colors.indigo, () => _addWater(model, 750))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWaterButton(String amount, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        _hapticFeedback();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 4),
            Text(
              amount,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickHydrationActions(WaterModel model) {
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
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(child: _buildActionButton('Custom Amount', Icons.add_circle, Colors.blue, () => _addCustomWater(model))),
              const SizedBox(width: 12),
              Expanded(child: _buildActionButton('Reset Today', Icons.refresh, Colors.red, () => _resetWater(model))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildActionButton('Set Goal', Icons.flag, Colors.green, () => _setWaterGoal(model))),
              const SizedBox(width: 12),
              Expanded(child: _buildActionButton('Reminders', Icons.notifications, Colors.orange, () => _toggleReminders())),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        _hapticFeedback();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHydrationTimeline() {
    final entries = [
      {'time': '08:00', 'amount': '250ml', 'type': 'Morning', 'icon': Icons.wb_sunny},
      {'time': '10:30', 'amount': '500ml', 'type': 'Pre-workout', 'icon': Icons.fitness_center},
      {'time': '12:00', 'amount': '250ml', 'type': 'Lunch', 'icon': Icons.restaurant},
      {'time': '15:00', 'amount': '250ml', 'type': 'Afternoon', 'icon': Icons.wb_sunny_outlined},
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
            Colors.orange.withOpacity(0.8),
            Colors.deepOrange.withOpacity(0.6),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Today\'s Hydration Timeline',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ...entries.map((entry) => _buildTimelineEntry(entry)).toList(),
        ],
      ),
    );
  }

  Widget _buildTimelineEntry(Map<String, dynamic> entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(entry['icon'], color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry['time'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  entry['type'],
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            entry['amount'],
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartReminders() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.indigo.withOpacity(0.8),
            Colors.purple.withOpacity(0.6),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.3),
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
              const Text(
                'Smart Reminders',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Switch(
                value: _smartReminders,
                onChanged: (value) {
                  setState(() {
                    _smartReminders = value;
                  });
                },
                activeColor: Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (_smartReminders) ...[
            _buildReminderCard('Morning Hydration', 'Drink 250ml within 30 min of waking', Icons.wb_sunny, Colors.orange),
            const SizedBox(height: 8),
            _buildReminderCard('Pre-Workout', 'Hydrate 500ml before exercise', Icons.fitness_center, Colors.red),
            const SizedBox(height: 8),
            _buildReminderCard('Evening Wind-down', 'Final 250ml 2 hours before bed', Icons.bedtime, Colors.indigo),
          ] else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Smart reminders are disabled. Enable to get personalized hydration alerts.',
                style: TextStyle(color: Colors.white70),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(String title, String description, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHydrationAnalytics() {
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
            'Hydration Analytics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(child: _buildAnalyticsCard('Weekly Avg', '2.1L', Icons.trending_up, Colors.green)),
              const SizedBox(width: 12),
              Expanded(child: _buildAnalyticsCard('Best Day', '3.2L', Icons.emoji_events, Colors.yellow)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildAnalyticsCard('Consistency', '85%', Icons.analytics, Colors.blue)),
              const SizedBox(width: 12),
              Expanded(child: _buildAnalyticsCard('Streak', '7 days', Icons.local_fire_department, Colors.orange)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
          ),
        ),
      ],
      ),
    );
  }

  // Helper methods
  void _calculateSmartGoal() {
    // Smart goal calculation based on body weight, activity level, and temperature
    double baseWater = _bodyWeight * 35; // 35ml per kg
    double activityMultiplier = 1 + (_activityLevel - 1) * 0.5;
    double temperatureMultiplier = _temperature > 25 ? 1.2 : 1.0;
    
    _dailyGoal = (baseWater * activityMultiplier * temperatureMultiplier).round();
  }

  void _updateHydrationStatus() {
    final progress = _currentIntake / _dailyGoal;
    if (progress >= 1.0) {
      _hydrationStatus = 'Excellent';
      _hydrationScore = 100.0;
    } else if (progress >= 0.8) {
      _hydrationStatus = 'Good';
      _hydrationScore = 85.0;
    } else if (progress >= 0.6) {
      _hydrationStatus = 'Fair';
      _hydrationScore = 70.0;
    } else {
      _hydrationStatus = 'Low';
      _hydrationScore = 50.0;
    }
  }

  Color _getHydrationColor() {
    if (_hydrationScore >= 80) return Colors.green;
    if (_hydrationScore >= 60) return Colors.orange;
    return Colors.red;
  }

  IconData _getHydrationIcon() {
    if (_hydrationScore >= 80) return Icons.check_circle;
    if (_hydrationScore >= 60) return Icons.warning;
    return Icons.error;
  }

  IconData _getInsightIcon() {
    if (_hydrationScore >= 80) return Icons.thumb_up;
    if (_hydrationScore >= 60) return Icons.trending_up;
    return Icons.water_drop;
  }

  String _getInsightMessage() {
    if (_hydrationScore >= 80) return 'Great hydration! Keep up the excellent work.';
    if (_hydrationScore >= 60) return 'Good progress! Try to drink a bit more water.';
    return 'Time to hydrate! Your body needs more water right now.';
  }

  String _getSmartRecommendation() {
    if (_temperature > 30) return 'Hot day detected! Increase water intake by 20%.';
    if (_activityLevel > 2.0) return 'High activity level! Drink extra water during exercise.';
    return 'Maintain consistent hydration throughout the day.';
  }

  void _addWater(WaterModel model, int amount) {
    model.addWater(amount);
    _currentIntake += amount;
    _updateHydrationStatus();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('💧 Added ${amount}ml water!'),
        backgroundColor: Colors.cyan,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _addCustomWater(WaterModel model) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Add Custom Amount', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Amount (ml)',
                labelStyle: TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('💧 Custom amount added!')),
              );
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _resetWater(WaterModel model) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Reset Today', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to reset today\'s water intake?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              model.resetToday();
              _currentIntake = 0;
              _updateHydrationStatus();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ Water intake reset!')),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _setWaterGoal(WaterModel model) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Set Daily Goal', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Daily goal (ml)',
                labelStyle: TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ Goal updated!')),
              );
            },
            child: const Text('Set Goal'),
          ),
        ],
      ),
    );
  }

  void _toggleReminders() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_smartReminders ? '🔔 Reminders enabled!' : '🔕 Reminders disabled!'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class WaterEntry {
  final DateTime timestamp;
  final int amount;
  final String type;

  WaterEntry({
    required this.timestamp,
    required this.amount,
    required this.type,
  });
}

class WaterBottlePainter extends CustomPainter {
  final double fillLevel;
  final double waveOffset;

  WaterBottlePainter({required this.fillLevel, required this.waveOffset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.cyan.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final wavePaint = Paint()
      ..color = Colors.blue.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    // Calculate fill height
    final fillHeight = size.height * fillLevel;
    final fillRect = Rect.fromLTWH(0, size.height - fillHeight, size.width, fillHeight);

    // Draw water fill
    canvas.drawRRect(
      RRect.fromRectAndRadius(fillRect, const Radius.circular(17)),
      paint,
    );

    // Draw wave effect
    if (fillLevel > 0) {
      final wavePath = Path();
      final waveHeight = 5.0;
      final waveLength = size.width / 3;

      wavePath.moveTo(0, size.height - fillHeight);
      for (double x = 0; x <= size.width; x += 1) {
        final y = size.height - fillHeight + 
            waveHeight * math.sin((x / waveLength) * 2 * math.pi + waveOffset * 2 * math.pi);
        wavePath.lineTo(x, y);
      }
      wavePath.lineTo(size.width, size.height);
      wavePath.lineTo(0, size.height);
      wavePath.close();

      canvas.drawPath(wavePath, wavePaint);
    }
  }

  @override
  bool shouldRepaint(WaterBottlePainter oldDelegate) {
    return oldDelegate.fillLevel != fillLevel || oldDelegate.waveOffset != waveOffset;
  }
}