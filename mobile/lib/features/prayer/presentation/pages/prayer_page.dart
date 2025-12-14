import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrayerPage extends StatefulWidget {
  final String userId;

  const PrayerPage({
    required this.userId,
    super.key,
  });

  @override
  State<PrayerPage> createState() => _PrayerPageState();
}

class _PrayerPageState extends State<PrayerPage> {
  static const _prefsKeyPrefix = 'prayer_start_date_';
  static const _prefsKeyPerformed = 'prayer_performed_';

  DateTime _startDate = DateTime.now();
  List<_TrackerItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('$_prefsKeyPrefix${widget.userId}');
    if (stored != null) {
      final parsed = DateTime.tryParse(stored);
      if (parsed != null) {
        _startDate = parsed;
      }
    }
    _recalculateTrackers(prefs);
    setState(() {
      _loading = false;
    });
  }

  void _recalculateTrackers([SharedPreferences? prefs]) async {
    prefs ??= await SharedPreferences.getInstance();

    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final startOnly = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final rawDays = todayOnly.difference(startOnly).inDays + 1;
    final safeDays = max(0, rawDays);

    final sunnahCount = safeDays * 6;
    final fastingCount = safeDays > 0 ? (safeDays / 3).floor() : 0;
    final werdCount = safeDays > 0 ? (safeDays / 30).round() : 0;

    final items = <_TrackerItem>[
      _TrackerItem(
        key: 'fajr',
        title: 'Fajr',
        arabicTitle: 'الفجر',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_fajr') ?? 0,
        color: Colors.teal,
        icon: Icons.wb_sunny_outlined,
      ),
      _TrackerItem(
        key: 'dhuhr',
        title: 'Dhuhr',
        arabicTitle: 'الظهر',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_dhuhr') ?? 0,
        color: Colors.indigo,
        icon: Icons.sunny,
      ),
      _TrackerItem(
        key: 'asr',
        title: 'Asr',
        arabicTitle: 'العصر',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_asr') ?? 0,
        color: Colors.blue,
        icon: Icons.wb_twilight,
      ),
      _TrackerItem(
        key: 'maghrib',
        title: 'Maghrib',
        arabicTitle: 'المغرب',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_maghrib') ?? 0,
        color: Colors.deepOrange,
        icon: Icons.nightlight_round,
      ),
      _TrackerItem(
        key: 'isha',
        title: 'Isha',
        arabicTitle: 'العشاء',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_isha') ?? 0,
        color: Colors.purple,
        icon: Icons.nightlight_outlined,
      ),
      _TrackerItem(
        key: 'sunnah',
        title: 'Sunnah Prayers',
        arabicTitle: 'صلاة السنة',
        total: sunnahCount,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_sunnah') ?? 0,
        color: Colors.deepPurple,
        icon: Icons.auto_awesome,
      ),
      _TrackerItem(
        key: 'qiyam',
        title: 'Qiyam',
        arabicTitle: 'القيام',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_qiyam') ?? 0,
        color: Colors.indigoAccent,
        icon: Icons.night_shelter,
      ),
      _TrackerItem(
        key: 'duha',
        title: 'Duha',
        arabicTitle: 'الضحى',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_duha') ?? 0,
        color: Colors.orange,
        icon: Icons.wb_sunny,
      ),
      _TrackerItem(
        key: 'shaf_witr',
        title: 'Shaf & Witr',
        arabicTitle: 'الشفع والوتر',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_shaf_witr') ?? 0,
        color: Colors.pinkAccent,
        icon: Icons.star_rate,
      ),
      _TrackerItem(
        key: 'fasting',
        title: 'Fasting',
        arabicTitle: 'الصيام',
        total: fastingCount,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_fasting') ?? 0,
        color: Colors.blueGrey,
        icon: Icons.water_drop_outlined,
      ),
      _TrackerItem(
        key: 'werd',
        title: 'Quran Werd',
        arabicTitle: 'ورد القرآن',
        total: werdCount,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_werd') ?? 0,
        color: Colors.green,
        icon: Icons.menu_book,
      ),
    ];

    setState(() {
      _items = items;
    });
  }

  Future<void> _incrementPerformed(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final currentVal = prefs.getInt('$_prefsKeyPerformed${widget.userId}_$key') ?? 0;
    await prefs.setInt('$_prefsKeyPerformed${widget.userId}_$key', currentVal + 1);
    _recalculateTrackers(prefs);
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  bool get _hasNoData =>
      _items.isEmpty || _items.every((item) => item.total == 0);

  void _navigateToPrayerSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PrayerSettingsPage(
          userId: widget.userId,
          currentStartDate: _startDate,
          onSaved: (newStartDate) {
            setState(() {
              _startDate = newStartDate;
            });
          },
        ),
      ),
    ).then((_) {
      _loadInitialData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prayer Tracker / متتبع الصلاة'),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSettingsSummary(),
                const SizedBox(height: 24),
                if (_hasNoData)
                  _buildNoDataMessage()
                else
                  ..._items.map(_buildTrackerItem),
              ],
            ),
    );
  }

  Widget _buildSettingsSummary() {
    final daysText = _items.isEmpty
        ? '0'
        : (_items.first.total).toString();

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Color(0xFF3b82f6), Color(0xFF1e40af)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إعدادات الصلاة',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'تاريخ البدء: ${_formatDate(_startDate)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'الأيام: $daysText',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue.shade700,
                  ),
                  onPressed: _navigateToPrayerSettings,
                  icon: const Icon(Icons.edit),
                  label: const Text('تعديل'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoDataMessage() {
    return Card(
      color: Colors.white10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: Text(
            'لا توجد بيانات متاحة',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildTrackerItem(_TrackerItem item) {
    final percentage = item.total > 0 ? ((item.performed / item.total) * 100).toStringAsFixed(0) : '0';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [item.color.withOpacity(0.9), item.color.withOpacity(0.5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: item.color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.icon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        item.arabicTitle,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$percentage%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الإجمالي: ${item.total}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'المنفذ: ${item.performed}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: item.performed >= item.total ? Colors.grey : Colors.white,
                    foregroundColor: item.color,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: item.performed >= item.total
                      ? null
                      : () async {
                          await _incrementPerformed(item.key);
                        },
                  child: const Text(
                    'تم',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackerItem {
  final String key;
  final String title;
  final String arabicTitle;
  final int total;
  final Color color;
  final IconData icon;
  int performed;

  _TrackerItem({
    required this.key,
    required this.title,
    required this.arabicTitle,
    required this.total,
    required this.color,
    required this.icon,
    required this.performed,
  });
}

// ============ Prayer Settings Page ============

class PrayerSettingsPage extends StatefulWidget {
  final String userId;
  final DateTime currentStartDate;
  final Function(DateTime) onSaved;

  const PrayerSettingsPage({
    required this.userId,
    required this.currentStartDate,
    required this.onSaved,
    super.key,
  });

  @override
  State<PrayerSettingsPage> createState() => _PrayerSettingsPageState();
}

class _PrayerSettingsPageState extends State<PrayerSettingsPage> {
  static const _prefsKeyPrefix = 'prayer_start_date_';
  static const _prefsKeyPerformed = 'prayer_performed_';
  
  late DateTime _selectedDate;
  List<_TrackerItem> _items = [];
  Map<String, TextEditingController> _performedControllers = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.currentStartDate;
    _loadItems();
  }

  void _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    for (final controller in _performedControllers.values) {
      controller.dispose();
    }
    _performedControllers = {};
    
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final startOnly = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    final rawDays = todayOnly.difference(startOnly).inDays + 1;
    final safeDays = max(0, rawDays);

    final sunnahCount = safeDays * 6;
    final fastingCount = safeDays > 0 ? (safeDays / 3).floor() : 0;
    final werdCount = safeDays > 0 ? (safeDays / 30).round() : 0;

    final items = <_TrackerItem>[
      _TrackerItem(
        key: 'fajr',
        title: 'Fajr',
        arabicTitle: 'الفجر',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_fajr') ?? 0,
        color: Colors.teal,
        icon: Icons.wb_sunny_outlined,
      ),
      _TrackerItem(
        key: 'dhuhr',
        title: 'Dhuhr',
        arabicTitle: 'الظهر',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_dhuhr') ?? 0,
        color: Colors.indigo,
        icon: Icons.sunny,
      ),
      _TrackerItem(
        key: 'asr',
        title: 'Asr',
        arabicTitle: 'العصر',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_asr') ?? 0,
        color: Colors.blue,
        icon: Icons.wb_twilight,
      ),
      _TrackerItem(
        key: 'maghrib',
        title: 'Maghrib',
        arabicTitle: 'المغرب',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_maghrib') ?? 0,
        color: Colors.deepOrange,
        icon: Icons.nightlight_round,
      ),
      _TrackerItem(
        key: 'isha',
        title: 'Isha',
        arabicTitle: 'العشاء',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_isha') ?? 0,
        color: Colors.purple,
        icon: Icons.nightlight_outlined,
      ),
      _TrackerItem(
        key: 'sunnah',
        title: 'Sunnah Prayers',
        arabicTitle: 'صلاة السنة',
        total: sunnahCount,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_sunnah') ?? 0,
        color: Colors.deepPurple,
        icon: Icons.auto_awesome,
      ),
      _TrackerItem(
        key: 'qiyam',
        title: 'Qiyam',
        arabicTitle: 'القيام',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_qiyam') ?? 0,
        color: Colors.indigoAccent,
        icon: Icons.night_shelter,
      ),
      _TrackerItem(
        key: 'duha',
        title: 'Duha',
        arabicTitle: 'الضحى',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_duha') ?? 0,
        color: Colors.orange,
        icon: Icons.wb_sunny,
      ),
      _TrackerItem(
        key: 'shaf_witr',
        title: 'Shaf & Witr',
        arabicTitle: 'الشفع والوتر',
        total: safeDays,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_shaf_witr') ?? 0,
        color: Colors.pinkAccent,
        icon: Icons.star_rate,
      ),
      _TrackerItem(
        key: 'fasting',
        title: 'Fasting',
        arabicTitle: 'الصيام',
        total: fastingCount,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_fasting') ?? 0,
        color: Colors.blueGrey,
        icon: Icons.water_drop_outlined,
      ),
      _TrackerItem(
        key: 'werd',
        title: 'Quran Werd',
        arabicTitle: 'ورد القرآن',
        total: werdCount,
        performed: prefs.getInt('$_prefsKeyPerformed${widget.userId}_werd') ?? 0,
        color: Colors.green,
        icon: Icons.menu_book,
      ),
    ];

    // Initialize text controllers
    for (var item in items) {
      _performedControllers[item.key] = TextEditingController(
        text: item.performed.toString(),
      );
    }

    setState(() {
      _items = items;
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final controller in _performedControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_prefsKeyPrefix${widget.userId}',
      _selectedDate.toIso8601String(),
    );

    // Save performed values
    for (var item in _items) {
      final value = int.tryParse(_performedControllers[item.key]?.text ?? '0') ?? 0;
      await prefs.setInt(
        '$_prefsKeyPerformed${widget.userId}_${item.key}',
        value.clamp(0, item.total),
      );
    }
    
    widget.onSaved(_selectedDate);
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الإعدادات بنجاح')),
    );
    Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(DateTime.now())
          ? DateTime.now()
          : _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  List<Widget> _buildPerformedEditors() {
    return _items.map((item) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [item.color.withOpacity(0.2), item.color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: item.color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  item.arabicTitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'الإجمالي: ${item.total}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(
                      width: 70,
                      child: TextField(
                        controller: _performedControllers[item.key],
                        keyboardType: TextInputType.number,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          hintText: '0',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.06),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.white30),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.white30),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.white),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        onChanged: (value) {
                          final num = int.tryParse(value) ?? 0;
                          if (num > item.total) {
                            _performedControllers[item.key]!.text = item.total.toString();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات الصلاة'),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0f172a), Color(0xFF1e293b)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 20),
                  Text(
                    'اختر تاريخ البدء',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF10b981), Color(0xFF059669)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'التاريخ المختار',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _formatDate(_selectedDate),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.green.shade700,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            onPressed: _pickDate,
                            icon: const Icon(Icons.calendar_today),
                            label: const Text(
                              'اختيار من التقويم',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'تعديل قيم المنفذ',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  ..._buildPerformedEditors(),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white30),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'إلغاء',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10b981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: _saveSettings,
                          child: const Text(
                            'حفظ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
