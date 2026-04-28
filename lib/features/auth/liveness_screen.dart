import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

// --- Colors ---
class AppColors {
  static const background = Color(0xFFF2F2F7);
  static const card = Color(0xFFFFFFFF);
  static const primary = Color(0xFF3D5AF1);
  static const navy = Color(0xFF1A2D6B);
  static const textPrimary = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF8A8A9A);
  static const yellow = Color(0xFFFFD95A);
  static const yellowBg = Color(0xFFFFF8DC);
  static const cameraRing = Color(0xFF3D5AF1);
  static const cameraBg = Color(0xFFDDE6FF);
}

// --- State ---
enum LivenessStatus { idle, faceDetected, actionRequired, verified, failed }

class LivenessState {
  final LivenessStatus status;
  final String? currentAction;
  final bool isCameraReady;
  final int actionIndex;

  const LivenessState({
    this.status = LivenessStatus.idle,
    this.currentAction,
    this.isCameraReady = false,
    this.actionIndex = 0,
  });

  LivenessState copyWith({
    LivenessStatus? status,
    String? currentAction,
    bool? isCameraReady,
    int? actionIndex,
  }) => LivenessState(
    status: status ?? this.status,
    currentAction: currentAction ?? this.currentAction,
    isCameraReady: isCameraReady ?? this.isCameraReady,
    actionIndex: actionIndex ?? this.actionIndex,
  );
}

class LivenessNotifier extends StateNotifier<LivenessState> {
  LivenessNotifier() : super(const LivenessState());

  final List<String> _actions = [
    "Blink Twice if you're safe",
    "Please Nod to open",
    "Smile to confirm",
  ];

  Timer? _timer;

  void startVerification() {
    state = state.copyWith(
      status: LivenessStatus.actionRequired,
      currentAction: _actions[0],
      actionIndex: 0,
    );
    _simulateVerification();
  }

  void _simulateVerification() {
    int step = 0;
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      step++;
      if (step < _actions.length) {
        state = state.copyWith(
          currentAction: _actions[step],
          actionIndex: step,
        );
      } else {
        timer.cancel();
        state = state.copyWith(status: LivenessStatus.verified);
      }
    });
  }

  void setCameraReady(bool ready) {
    state = state.copyWith(
      isCameraReady: ready,
      status: ready ? LivenessStatus.faceDetected : LivenessStatus.idle,
    );
  }

  void reset() {
    _timer?.cancel();
    state = const LivenessState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final livenessProvider = StateNotifierProvider<LivenessNotifier, LivenessState>(
  (ref) => LivenessNotifier(),
);

// --- Screen ---
class LivenessScreen extends ConsumerStatefulWidget {
  const LivenessScreen({super.key});

  @override
  ConsumerState<LivenessScreen> createState() => _LivenessScreenState();
}

class _LivenessScreenState extends ConsumerState<LivenessScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Simulate camera becoming ready after 1.5s
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        ref.read(livenessProvider.notifier).setCameraReady(true);
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(livenessProvider);

    // Navigate to dashboard on success
    ref.listen(livenessProvider, (prev, next) {
      if (next.status == LivenessStatus.verified) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted)
            Navigator.of(context).pushReplacementNamed('/verification-success');
        });
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildIcon(),
                  const SizedBox(height: 20),
                  _buildTitle(),
                  const SizedBox(height: 8),
                  _buildSubtitle(),
                  const SizedBox(height: 16),
                  _buildInstructionPill(state),
                  const SizedBox(height: 28),
                  _buildCameraCircle(state),
                  const SizedBox(height: 24),
                  if (state.status == LivenessStatus.actionRequired)
                    _buildActionPill(state),
                  if (state.status == LivenessStatus.actionRequired)
                    const SizedBox(height: 20),
                  _buildEncryptedBadge(),
                  const SizedBox(height: 28),
                  _buildStartButton(state),
                  const SizedBox(height: 14),
                  _buildCancelButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.cameraBg,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.face_retouching_natural,
        color: AppColors.primary,
        size: 28,
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      'Identity Verification',
      style: GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'We need to perform a quick liveness check',
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
    );
  }

  Widget _buildInstructionPill(LivenessState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.info_outline,
            size: 14,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 6),
          Text(
            state.status == LivenessStatus.verified
                ? 'Verification complete ✓'
                : 'Center your face in the frame',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraCircle(LivenessState state) {
    final isActive =
        state.status == LivenessStatus.actionRequired ||
        state.status == LivenessStatus.faceDetected;
    final isVerified = state.status == LivenessStatus.verified;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (_, __) {
        return Transform.scale(
          scale: isActive ? _pulseAnimation.value : 1.0,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isVerified
                    ? Colors.green
                    : isActive
                    ? AppColors.cameraRing
                    : AppColors.cameraRing.withOpacity(0.5),
                width: isActive ? 4 : 3,
              ),
              color: AppColors.cameraBg,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.2),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: isVerified
                  ? const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 60,
                    )
                  : Icon(
                      Icons.videocam_outlined,
                      color: AppColors.primary.withOpacity(0.5),
                      size: 48,
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionPill(LivenessState state) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: Container(
        key: ValueKey(state.currentAction),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.yellow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          state.currentAction ?? '',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF7A5800),
          ),
        ),
      ),
    );
  }

  Widget _buildEncryptedBadge() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'End-to-end encrypted',
          style: GoogleFonts.inter(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStartButton(LivenessState state) {
    final isEnabled = state.status == LivenessStatus.faceDetected;
    final isVerified = state.status == LivenessStatus.verified;
    final isLoading = state.status == LivenessStatus.actionRequired;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isEnabled
            ? () => ref.read(livenessProvider.notifier).startVerification()
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isVerified ? Colors.green : AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isVerified ? 'Verified ✓' : 'Start Verification',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  if (!isVerified) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return TextButton(
      onPressed: () => ref.read(livenessProvider.notifier).reset(),
      child: Text(
        'Cancel',
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
