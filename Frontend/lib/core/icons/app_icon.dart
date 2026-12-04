import 'package:iconify_flutter_plus/iconify_flutter_plus.dart';
import 'package:iconify_flutter_plus/icons/mingcute.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppIcons {
  static const add = Mingcute.add_circle_line;
  static const addTask = Mingcute.list_check_line;
  static const back = Mingcute.arrow_left_line;
  static const calendar = Mingcute.calendar_line;
  static const calendarAvailable = Mingcute.check_circle_line;
  static const calendarMonth = Mingcute.calendar_line;
  static const check = Mingcute.check_line;
  static const chevronDown = Mingcute.down_line;
  static const chevronRight = Mingcute.arrow_right_line;
  static const dashboard = Mingcute.dashboard_line;
  static const energy = Mingcute.lightning_line;
  static const flag = Mingcute.flag_1_line;
  static const flagSelected = Mingcute.flag_1_fill;
  static const flow = Mingcute.chart_line_line;
  static const help = Mingcute.question_line;
  static const home = Mingcute.home_3_line;
  static const homeSelected = Mingcute.home_3_fill;
  static const hub = Mingcute.share_2_line;
  static const insights = Mingcute.chart_line_line;
  static const insightsSelected = Mingcute.chart_line_fill;
  static const lightbulb = Mingcute.bulb_line;
  static const mailRead = Mingcute.mail_open_line;
  static const more = Mingcute.more_2_line;
  static const notification = Mingcute.notification_line;
  static const pieChart = Mingcute.chart_pie_line;
  static const profile = Mingcute.user_3_line;
  static const search = Mingcute.search_line;
  static const settings = Mingcute.settings_4_line;
  static const settingsSelected = Mingcute.settings_4_fill;
  static const sort = Mingcute.sort_ascending_line;
  static const taskList = Mingcute.list_check_2_line;
  static const taskListSelected = Mingcute.list_check_2_fill;
  static const today = Mingcute.calendar_line;
  static const trend = Mingcute.chart_line_line;
  static const forward = Mingcute.arrow_right_line;
  static const edit = Mingcute.edit_2_line;
  static const work = Mingcute.briefcase_line;
  static const activity = Mingcute.run_line;
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = 24, this.color});

  final String icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Iconify(
      icon,
      size: size,
      color: color ?? IconTheme.of(context).color,
    );
  }
}
