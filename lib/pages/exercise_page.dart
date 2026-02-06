import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers.dart';

class ExercisePage extends StatefulWidget {
  const ExercisePage({super.key});

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _cardController;
  
  late Animation<double> _pulseAnimation;
  late Animation<double> _cardAnimation;

  Timer? _workoutTimer;
  Duration _workoutDuration = Duration.zero;
  bool _isWorkoutActive = false;
  String _currentExercise = '';

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(duration: const Duration(seconds: 2), vsync: this);
    _cardController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _cardAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.elasticOut),
    );
    
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _cardController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _cardController.dispose();
    _workoutTimer?.cancel();
    super.dispose();
  }

  void _hapticFeedback() {
    HapticFeedback.lightImpact();
  }

  void _startWorkoutTimer() {
    if (_isWorkoutActive) return;
    
    setState(() {
      _isWorkoutActive = true;
      _workoutDuration = Duration.zero;
    });
    
    _workoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _workoutDuration = Duration(seconds: timer.tick);
      });
    });
    
    _hapticFeedback();
  }

  void _stopWorkoutTimer() {
    if (!_isWorkoutActive) return;
    
    _workoutTimer?.cancel();
    setState(() {
      _isWorkoutActive = false;
    });
    
    _hapticFeedback();
  }

  void _saveWorkout() {
    if (_workoutDuration.inMinutes > 0 && _currentExercise.isNotEmpty) {
      context.read<ExerciseModel>().addEntry(_currentExercise, _workoutDuration.inMinutes);
      _showWorkoutCompleteDialog();
      
      // Reset timer after saving
      setState(() {
        _workoutDuration = Duration.zero;
        _currentExercise = '';
        _isWorkoutActive = false;
      });
      _workoutTimer?.cancel();
    } else {
      // Show error if trying to save without proper data
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_currentExercise.isEmpty 
            ? 'Please select an exercise type first!' 
            : 'Workout must be at least 1 minute to save!'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showWorkoutCompleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Workout Complete! 🎉', style: TextStyle(color: Colors.white)),
        content: Text(
          'Great job! You completed ${_workoutDuration.inMinutes} minutes of $_currentExercise.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Awesome!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ExerciseModel>();
    
    return SingleChildScrollView(
      child: Column(
        children: [
          // Hero Section with Workout Timer
          _buildHeroSection(),
          
          const SizedBox(height: 20),
          
          // Quick Exercise Cards
          _buildQuickExerciseCards(),
          
          const SizedBox(height: 20),
          
          // Workout Timer Section
          _buildWorkoutTimerSection(),
          
          const SizedBox(height: 20),
          
          // Exercise History
          _buildExerciseHistory(model),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    final model = context.watch<ExerciseModel>();
    final totalMinutes = model.entries.fold<int>(0, (sum, entry) => sum + entry.durationMinutes);
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple.withOpacity(0.8),
            Colors.deepPurple.withOpacity(0.6),
            Colors.indigo.withOpacity(0.4),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Animated Exercise Icon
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
                    Icons.fitness_center,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 20),
          
          // Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.timer,
                title: 'Total Time',
                value: '${totalMinutes}m',
              ),
              _buildStatItem(
                icon: Icons.sports,
                title: 'Sessions',
                value: '${model.entries.length}',
              ),
              _buildStatItem(
                icon: Icons.local_fire_department,
                title: 'Calories',
                value: '${(totalMinutes * 8).round()}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickExerciseCards() {
    final exercises = [
      {'name': 'Running', 'icon': Icons.directions_run, 'color': Colors.red},
      {'name': 'Cycling', 'icon': Icons.directions_bike, 'color': Colors.orange},
      {'name': 'Yoga', 'icon': Icons.self_improvement, 'color': Colors.green},
      {'name': 'Strength', 'icon': Icons.fitness_center, 'color': Colors.blue},
      {'name': 'Swimming', 'icon': Icons.pool, 'color': Colors.cyan},
      {'name': 'Walking', 'icon': Icons.directions_walk, 'color': Colors.purple},
    ];
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Exercises',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              return _buildExerciseCard(
                name: exercise['name'] as String,
                icon: exercise['icon'] as IconData,
                color: exercise['color'] as Color,
                onTap: () {
                  _hapticFeedback();
                  _currentExercise = exercise['name'] as String;
                  _showExerciseDialog(exercise['name'] as String);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard({
    required String name,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AnimatedBuilder(
      animation: _cardAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * _cardAnimation.value),
          child: Opacity(
            opacity: _cardAnimation.value,
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.8),
                      color.withOpacity(0.6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: Colors.white, size: 28),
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildWorkoutTimerSection() {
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
        children: [
          const Text(
            'Workout Timer',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          // Timer Display
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.orange.withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Timer Circle
                SizedBox(
                  width: 180,
                  height: 180,
                  child: CircularProgressIndicator(
                    value: _isWorkoutActive ? (_workoutDuration.inSeconds % 60) / 60 : 0,
                    strokeWidth: 8,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _isWorkoutActive ? Colors.orange : Colors.white,
                    ),
                  ),
                ),
                // Timer Text
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${_workoutDuration.inMinutes.toString().padLeft(2, '0')}:${(_workoutDuration.inSeconds % 60).toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      _isWorkoutActive ? 'Active' : 'Ready',
                      style: TextStyle(
                        fontSize: 14,
                        color: _isWorkoutActive ? Colors.orange : Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Timer Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTimerButton(
                icon: _isWorkoutActive ? Icons.pause : Icons.play_arrow,
                label: _isWorkoutActive ? 'Pause' : 'Start',
                color: _isWorkoutActive ? Colors.red : Colors.green,
                onTap: _isWorkoutActive ? _stopWorkoutTimer : _startWorkoutTimer,
              ),
              if (_workoutDuration.inMinutes > 0 || _currentExercise.isNotEmpty)
                _buildTimerButton(
                  icon: Icons.save,
                  label: 'Save',
                  color: Colors.blue,
                  onTap: _saveWorkout,
                ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Current Exercise Display
          if (_currentExercise.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.fitness_center, color: Colors.orange, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Current: $_currentExercise',
                    style: const TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimerButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AnimatedBuilder(
      animation: _cardAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.9 + (0.1 * _cardAnimation.value),
          child: Opacity(
            opacity: _cardAnimation.value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.8)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildExerciseHistory(ExerciseModel model) {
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
              const Icon(Icons.history, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              const Text(
                'Exercise History',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (model.entries.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(Icons.fitness_center, color: Colors.white.withOpacity(0.6), size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'No exercises yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start your first workout!',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            )
          else
            ...model.entries.take(5).map((entry) {
              final date = DateTime.parse(entry.dateIso).toLocal();
              final dateStr = DateFormat('MMM d, HH:mm').format(date);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.fitness_center, color: Colors.white.withOpacity(0.8), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.type,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            dateStr,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${entry.durationMinutes}m',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  void _showExerciseDialog(String exerciseName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text('Start $exerciseName', style: const TextStyle(color: Colors.white)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
            Text(
              'Ready to start your $exerciseName workout?',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
          TextField(
              onChanged: (value) => _currentExercise = value.isNotEmpty ? value : exerciseName,
              decoration: InputDecoration(
                labelText: 'Exercise Name',
                labelStyle: const TextStyle(color: Colors.white70),
                hintText: exerciseName,
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.orange),
                ),
              ),
              style: const TextStyle(color: Colors.white),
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
              _startWorkoutTimer();
            },
            child: const Text('Start Workout'),
          ),
        ],
      ),
    );
  }
}

