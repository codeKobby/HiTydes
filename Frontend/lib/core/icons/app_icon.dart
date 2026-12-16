import 'package:iconify_flutter_plus/iconify_flutter_plus.dart';
import 'package:iconify_flutter_plus/icons/tabler.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppIcons {
  static const add = Tabler.plus;
  static const addTask = Tabler.list_check;
  static const back = Tabler.arrow_left;
  static const calendar = Tabler.calendar;
  static const calendarAvailable = Tabler.calendar_event;
  static const calendarMonth = Tabler.calendar;
  static const check = Tabler.check;
  static const chevronDown = Tabler.chevron_down;
  static const chevronRight = Tabler.chevron_right;
  static const close = Tabler.x;
  static const dashboard = Tabler.layout_dashboard;
  static const energy = Tabler.bolt;
  static const flag = Tabler.flag;
  static const flow = Tabler.activity_heartbeat;
  static const help = Tabler.help;
  static const home = Tabler.home;
  static const hub = Tabler.network;
  static const insights = Tabler.chart_line;
  static const lightbulb = Tabler.bulb;
  static const mailRead = Tabler.mail_opened;
  static const more = Tabler.dots_vertical;
  static const notification = Tabler.bell;
  static const pieChart = Tabler.chart_pie;
  static const profile = Tabler.user_circle;
  static const search = Tabler.search;
  static const settings = Tabler.settings;
  static const sort = Tabler.sort_ascending;
  static const taskList = Tabler.list_check;
  static const today = Tabler.calendar_time;
  static const trend = Tabler.chart_line;
  static const forward = Tabler.arrow_right;
  static const edit = Tabler.edit;
  static const work = Tabler.briefcase;
  static const activity = Tabler.activity;
  static const filter = Tabler.adjustments_horizontal;
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = 24, this.color});

  // Some generated Iconify SVGs include a filled full-canvas path.
  static final _canvasPath = RegExp(
    r'<path\b(?=[^>]*\bd="(?:M0 0h24v24H0z|M24 0H0v24h24z)")[^>]*/>',
  );
  // Generated outline SVGs set both fill and stroke, which paints them solid.
  static final _filledStrokeElement = RegExp(
    r'(<(?:g|path|circle|rect|ellipse|polyline|polygon|line)\b(?=[^>]*\bstroke="currentColor")[^>]*?\bfill=)"currentColor"',
  );

  final String icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final outlineIcon = icon
        .replaceAll(_canvasPath, '')
        .replaceAllMapped(
          _filledStrokeElement,
          (match) => '${match.group(1)}"none"',
        );

    return Iconify(
      outlineIcon,
      size: size,
      color: color ?? IconTheme.of(context).color,
    );
  }
}
