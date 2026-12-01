import 'package:flutter/material.dart';
import '../../../app/router.dart';
import '../../../app/theme.dart';

class QuickActionFab extends StatefulWidget {
  const QuickActionFab({super.key});

  @override
  State<QuickActionFab> createState() => _QuickActionFabState();
}

class _QuickActionFabState extends State<QuickActionFab>
    with SingleTickerProviderStateMixin {
  bool _isOpen = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  void _toggle() {
    setState(() => _isOpen = !_isOpen);
    if (_isOpen) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_isOpen) ...[
          FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              alignment: Alignment.bottomRight,
              child: _buildActionsPopup(context),
            ),
          ),
          const SizedBox(height: 12),
        ],
        FloatingActionButton(
          onPressed: _toggle,
          backgroundColor: AppColors.navy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: AnimatedRotation(
            turns: _isOpen ? 0.125 : 0,
            duration: const Duration(milliseconds: 250),
            child: Icon(
              _isOpen ? Icons.close : Icons.add,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionsPopup(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2A3A5C),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _actionBtn(
            icon: Icons.edit_outlined,
            tooltip: 'Manual entry',
            onTap: () {
              _toggle();
              Navigator.of(context).pushNamed(
                AppRoutes.addTransaction,
                arguments: const AddTransactionArgs(initialTabIndex: 0),
              );
            },
          ),
          const SizedBox(width: 8),
          _actionBtn(
            icon: Icons.qr_code_scanner,
            tooltip: 'Scan receipt',
            onTap: () {
              _toggle();
              Navigator.of(context).pushNamed(
                AppRoutes.addTransaction,
                arguments: const AddTransactionArgs(initialTabIndex: 1),
              );
            },
          ),
          const SizedBox(width: 8),
          _actionBtn(
            icon: Icons.upload_file_outlined,
            tooltip: 'Upload batch',
            onTap: () {
              _toggle();
              Navigator.of(context).pushNamed(
                AppRoutes.addTransaction,
                arguments: const AddTransactionArgs(initialTabIndex: 2),
              );
            },
          ),
          const SizedBox(width: 8),
          _actionBtn(
            icon: Icons.close,
            tooltip: 'Close',
            onTap: _toggle,
            isActive: true,
          ),
        ],
      ),
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isActive ? AppColors.navy : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: isActive ? Colors.white : AppColors.navy,
            size: 20,
          ),
        ),
      ),
    );
  }
}
