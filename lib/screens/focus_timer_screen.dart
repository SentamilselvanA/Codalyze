import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';
import '../utils/app_colors.dart';
import 'package:flutter_animate/flutter_animate.dart';

class FocusTimerScreen extends StatelessWidget {
  const FocusTimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TimerProvider>(
      builder: (context, timer, child) {
        if (!timer.isRunning && timer.activeTask == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (Navigator.canPop(context)) Navigator.pop(context);
          });
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.background,
                  AppColors.primary.withOpacity(0.05),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            _buildAppBar(context),
                            const Spacer(),
                            _buildTimerDisplay(context, timer),
                            const SizedBox(height: 30),
                            _buildTaskInfo(timer),
                            const Spacer(),
                            _buildPresets(timer),
                            const SizedBox(height: 30),
                            _buildControls(timer),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.expand_more, color: AppColors.textMain, size: 32),
          ),
          const Text(
            'FOCUS SESSION',
            style: TextStyle(
              color: AppColors.textDim,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 48), // Spacer for balance
        ],
      ),
    );
  }

  Widget _buildTimerDisplay(BuildContext context, TimerProvider timer) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: 280,
          width: 280,
          child: CircularProgressIndicator(
            value: timer.progress,
            strokeWidth: 8,
            backgroundColor: AppColors.card,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              timer.timerString,
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w300,
                color: AppColors.textMain,
                fontFamily: 'monospace',
              ),
            ),
            Text(
              timer.isCountUp ? 'STOPWATCH' : 'COUNTDOWN',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.primary.withOpacity(0.7),
                letterSpacing: 4,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack);
  }

  Widget _buildTaskInfo(TimerProvider timer) {
    String title = 'No Task Selected';
    String subtitle = '';

    if (timer.activeTask != null) {
      title = timer.activeTask!.title;
      subtitle = timer.activeTask!.category.name.toUpperCase();
    } else if (timer.activeLeetCodeQuestion != null) {
      title = timer.activeLeetCodeQuestion!.title;
      subtitle = 'LEETCODE • ${timer.activeLeetCodeQuestion!.difficulty.name.toUpperCase()}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textMain,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.textDim, fontSize: 14),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1);
  }

  Widget _buildPresets(TimerProvider timer) {
    if (timer.isRunning) return const SizedBox(height: 50);

    final presets = [1, 5, 10, 25, 60];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ...presets.map((m) => GestureDetector(
          onTap: () => timer.setDuration(m),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: timer.secondsRemaining == m * 60 ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: timer.secondsRemaining == m * 60 ? AppColors.primary : AppColors.card,
              ),
            ),
            child: Text(
              '${m}m',
              style: TextStyle(
                color: timer.secondsRemaining == m * 60 ? AppColors.primary : AppColors.textDim,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        )),
        const SizedBox(width: 10),
        IconButton(
          icon: Icon(
            timer.isCountUp ? Icons.timer_outlined : Icons.av_timer,
            color: timer.isCountUp ? AppColors.primary : AppColors.textDim,
          ),
          onPressed: () => timer.toggleMode(),
          tooltip: 'Toggle Stopwatch Mode',
        ),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildControls(TimerProvider timer) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildCircleButton(
          icon: Icons.stop,
          color: AppColors.error,
          onPressed: () => timer.stopTimer(),
        ),
        const SizedBox(width: 30),
        _buildCircleButton(
          icon: timer.isPaused || !timer.isRunning ? Icons.play_arrow : Icons.pause,
          size: 80,
          isPrimary: true,
          onPressed: () {
            if (!timer.isRunning) {
              timer.startTimer(timer.activeTask!, minutes: timer.secondsRemaining ~/ 60, countUp: timer.isCountUp);
            } else if (timer.isPaused) {
              timer.resumeTimer();
            } else {
              timer.pauseTimer();
            }
          },
        ),
        const SizedBox(width: 30),
        _buildCircleButton(
          icon: Icons.refresh,
          color: AppColors.info,
          onPressed: () => timer.resetTimer(),
        ),
      ],
    ).animate().slideY(begin: 0.2, delay: 500.ms).fadeIn();
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onPressed,
    Color? color,
    double size = 60,
    bool isPrimary = false,
  }) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isPrimary ? AppColors.primary : AppColors.card,
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                )
              ]
            : null,
      ),
      child: IconButton(
        icon: Icon(icon, color: isPrimary ? Colors.white : (color ?? AppColors.textMain), size: size / 2),
        onPressed: onPressed,
      ),
    );
  }
}
