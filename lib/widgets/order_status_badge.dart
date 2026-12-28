import 'package:material_ui/material_ui.dart';
import '../config/app_theme.dart';
import '../models/cart_models.dart';

class OrderStatusBadge extends StatelessWidget {
  final LocalOrder order;

  const OrderStatusBadge({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final step = order.trackingStep;
    final Color bg;
    final Color fg;

    if (step == 3) {
      bg = AppColors.successSoft;
      fg = AppColors.success;
    } else if (step == 2) {
      bg = const Color(0xFFE8F1FD);
      fg = const Color(0xFF1D5EC4);
    } else if (step == -1) {
      bg = AppColors.crimson.withValues(alpha: 0.10);
      fg = AppColors.crimson;
    } else {
      bg = AppColors.goldSoft;
      fg = AppColors.goldDark;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        order.statusLabel,
        style: TextStyle(
          color: fg,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
