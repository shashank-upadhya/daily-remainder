//Initial UI

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:convert';
// import 'dart:async';
// import 'package:audioplayers/audioplayers.dart';

// class Reminder {
//   final int id;
//   final String day;
//   final TimeOfDay time;
//   final String activity;
//   final DateTime createdAt;

//   Reminder({
//     required this.id,
//     required this.day,
//     required this.time,
//     required this.activity,
//     required this.createdAt,
//   });

//   String get formattedTime {
//     final hour = time.hour.toString().padLeft(2, '0');
//     final minute = time.minute.toString().padLeft(2, '0');
//     return '$hour:$minute';
//   }

//   Map<String, dynamic> toJson() => {
//         'id': id,
//         'day': day,
//         'activity': activity,
//         'hour': time.hour,
//         'minute': time.minute,
//         'createdAt': createdAt.millisecondsSinceEpoch,
//       };

//   factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
//         id: json['id'],
//         day: json['day'],
//         activity: json['activity'],
//         time: TimeOfDay(hour: json['hour'], minute: json['minute']),
//         createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
//       );
// }

// void main() => runApp(const MyApp());

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Daily Reminder App',
//       theme: ThemeData(
//         primarySwatch: Colors.deepPurple,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//         scaffoldBackgroundColor: Colors.deepPurple.shade50,
//       ),
//       home: const ReminderApp(),
//     );
//   }
// }

// class ReminderApp extends StatefulWidget {
//   const ReminderApp({super.key});
//   @override
//   State<ReminderApp> createState() => _ReminderAppState();
// }

// class _ReminderAppState extends State<ReminderApp> with WidgetsBindingObserver {
//   String? selectedDay;
//   TimeOfDay? selectedTime;
//   String? selectedActivity;
//   List<Reminder> reminders = [];
//   Timer? reminderTimer;
//   Set<int> _shownInAppAlerts = {};

//   final List<String> daysOfWeek = [
//     'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
//   ];
//   final Map<String, int> dayIndexMap = {
//     'Monday': 1, 'Tuesday': 2, 'Wednesday': 3, 'Thursday': 4,
//     'Friday': 5, 'Saturday': 6, 'Sunday': 7
//   };
//   final List<String> activities = [
//     'Wake up', 'Go to gym', 'Breakfast', 'Meetings', 'Lunch', 'Quick nap',
//     'Go to library', 'Dinner', 'Go to sleep'
//   ];

//   final AudioPlayer _audioPlayer = AudioPlayer();

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _loadReminders();
//     startReminderChecker();
//   }

//   @override
//   void dispose() {
//     reminderTimer?.cancel();
//     WidgetsBinding.instance.removeObserver(this);
//     _audioPlayer.dispose();
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       startReminderChecker();
//     } else {
//       reminderTimer?.cancel();
//     }
//   }

//   void startReminderChecker() {
//     reminderTimer?.cancel();
//     reminderTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
//       checkReminders();
//     });
//   }

//   void checkReminders() {
//     final now = DateTime.now();
//     final currentTime = TimeOfDay.fromDateTime(now);

//     for (final reminder in List<Reminder>.from(reminders)) {
//       if (dayIndexMap[reminder.day] == now.weekday &&
//           reminder.time.hour == currentTime.hour &&
//           reminder.time.minute == currentTime.minute &&
//           !_shownInAppAlerts.contains(reminder.id)) {
//         _showInAppReminderNotification(reminder);
//         HapticFeedback.heavyImpact();
//         _shownInAppAlerts.add(reminder.id);
//       }
//     }
//   }

//   Future<void> _playChimeSound() async {
//     try {
//       await _audioPlayer.play(AssetSource('chime_sound.mp3'));
//     } catch (e) {
//       print('Error playing chime sound: $e');
//     }
//   }

//   void _showInAppReminderNotification(Reminder reminder) async {
//     if (!mounted) return;

//     await _playChimeSound();

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//           title: Row(
//             children: [
//               const Icon(Icons.alarm, color: Colors.orange, size: 30),
//               const SizedBox(width: 10),
//               const Text('Reminder', style: TextStyle(color: Colors.deepPurple)),
//             ],
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 reminder.activity,
//                 style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple),
//               ),
//               const SizedBox(height: 15),
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.deepPurple.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         const Icon(Icons.calendar_today, size: 16, color: Colors.deepPurple),
//                         const SizedBox(width: 8),
//                         Text(reminder.day, style: const TextStyle(fontWeight: FontWeight.w600)),
//                       ],
//                     ),
//                     const SizedBox(height: 5),
//                     Row(
//                       children: [
//                         const Icon(Icons.access_time, size: 16, color: Colors.deepPurple),
//                         const SizedBox(width: 8),
//                         Text(reminder.formattedTime, style: const TextStyle(fontWeight: FontWeight.w600)),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               style: TextButton.styleFrom(
//                 backgroundColor: Colors.deepPurple,
//                 foregroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//               ),
//               child: const Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 child: Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _loadReminders() async {
//     final prefs = await SharedPreferences.getInstance();
//     final String? remindersString = prefs.getString('reminders');
//     if (remindersString != null) {
//       final List<dynamic> remindersJson = jsonDecode(remindersString);
//       if(mounted) {
//         setState(() {
//           reminders = remindersJson.map((json) => Reminder.fromJson(json)).toList();
//           _sortReminders();
//         });
//       }
//     }
//   }

//   Future<void> _saveReminders() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('reminders', jsonEncode(reminders.map((r) => r.toJson()).toList()));
//   }

//   void _sortReminders() {
//     reminders.sort((a, b) {
//       int dayCompare = dayIndexMap[a.day]!.compareTo(dayIndexMap[b.day]!);
//       if (dayCompare != 0) return dayCompare;
//       double aTime = a.time.hour + a.time.minute / 60.0;
//       double bTime = b.time.hour + b.time.minute / 60.0;
//       return aTime.compareTo(bTime);
//     });
//   }

//   Future<void> _selectTime() async {
//     final TimeOfDay? picked = await showTimePicker(
//       context: context,
//       initialTime: selectedTime ?? TimeOfDay.now(),
//     );
//     if (picked != null && picked != selectedTime) {
//       setState(() => selectedTime = picked);
//     }
//   }

//   void _addReminder() {
//     if (selectedDay != null && selectedTime != null && selectedActivity != null) {
//       final newReminder = Reminder(
//         id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
//         day: selectedDay!,
//         time: selectedTime!,
//         activity: selectedActivity!,
//         createdAt: DateTime.now(),
//       );

//       setState(() {
//         reminders.add(newReminder);
//         _sortReminders();
//       });

//       _saveReminders();

//       setState(() {
//         selectedDay = null;
//         selectedTime = null;
//         selectedActivity = null;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Reminder added!'),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Please fill all fields'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   void _deleteReminder(int index) {
//     setState(() {
//       reminders.removeAt(index);
//     });
//     _saveReminders();
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Reminder deleted'),
//         backgroundColor: Colors.orange,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Daily Reminder App'),
//         backgroundColor: Colors.deepPurple,
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Colors.deepPurple.shade100, Colors.white],
//           ),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               // Form Section
//               Card(
//                 elevation: 8,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text('Add New Reminder',
//                           style: TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.deepPurple)),
//                       const SizedBox(height: 20),

//                       // Day Dropdown
//                       DropdownButtonFormField<String>(
//                         value: selectedDay,
//                         hint: const Text('Select day'),
//                         decoration: InputDecoration(
//                           labelText: 'Day of the Week',
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                           prefixIcon: const Icon(Icons.calendar_today),
//                         ),
//                         items: daysOfWeek.map((String day) {
//                           return DropdownMenuItem<String>(value: day, child: Text(day));
//                         }).toList(),
//                         onChanged: (String? newValue) => setState(() => selectedDay = newValue),
//                       ),
//                       const SizedBox(height: 16),

//                       // Time Picker
//                       InkWell(
//                         onTap: _selectTime,
//                         child: InputDecorator(
//                           decoration: InputDecoration(
//                             labelText: 'Time',
//                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                             prefixIcon: const Icon(Icons.access_time),
//                           ),
//                           child: Text(
//                             selectedTime != null ? selectedTime!.format(context) : 'Select time',
//                             style: const TextStyle(fontSize: 16),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 16),

//                       // Activity Dropdown
//                       DropdownButtonFormField<String>(
//                         value: selectedActivity,
//                         hint: const Text('Select activity'),
//                         decoration: InputDecoration(
//                           labelText: 'Activity',
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                           prefixIcon: const Icon(Icons.task),
//                         ),
//                         items: activities.map((String activity) {
//                           return DropdownMenuItem<String>(value: activity, child: Text(activity));
//                         }).toList(),
//                         onChanged: (String? newValue) => setState(() => selectedActivity = newValue),
//                       ),
//                       const SizedBox(height: 20),

//                       ElevatedButton.icon(
//                         icon: const Icon(Icons.add_alarm),
//                         label: const Text('Add Reminder'),
//                         onPressed: _addReminder,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.deepPurple,
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 15),
//                           minimumSize: const Size(double.infinity, 50),
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 20),

//               // Reminders List
//               Expanded(
//                 child: Card(
//                   elevation: 8,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                   child: Padding(
//                     padding: const EdgeInsets.all(20.0),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text('Your Reminders (${reminders.length})',
//                             style: const TextStyle(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.deepPurple)),
//                         const SizedBox(height: 15),
//                         Expanded(
//                           child: reminders.isEmpty
//                               ? Center(
//                                   child: Column(
//                                     mainAxisAlignment: MainAxisAlignment.center,
//                                     children: [
//                                       Icon(Icons.schedule, size: 60, color: Colors.grey.shade400),
//                                       const SizedBox(height: 10),
//                                       const Text('No reminders yet', style: TextStyle(fontSize: 16, color: Color.fromARGB(255, 76, 70, 70))),
//                                     ],
//                                   ),
//                                 )
//                               : ListView.builder(
//                                   itemCount: reminders.length,
//                                   itemBuilder: (context, index) {
//                                     final reminder = reminders[index];
//                                     return Card(
//                                       margin: const EdgeInsets.only(bottom: 10),
//                                       child: ListTile(
//                                         leading: CircleAvatar(
//                                           backgroundColor: Colors.deepPurple.shade100,
//                                           child: const Icon(Icons.alarm, color: Colors.deepPurple),
//                                         ),
//                                         title: Text(reminder.activity, style: const TextStyle(fontWeight: FontWeight.bold)),
//                                         subtitle: Text('${reminder.day} at ${reminder.formattedTime}'),
//                                         trailing: IconButton(
//                                           icon: const Icon(Icons.delete, color: Colors.red),
//                                           onPressed: () => _deleteReminder(index),
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


// Enhanced UI

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

class Reminder {
  final int id;
  final String day;
  final TimeOfDay time;
  final String activity;
  final DateTime createdAt;
  final Color color;
  final IconData icon;

  Reminder({
    required this.id,
    required this.day,
    required this.time,
    required this.activity,
    required this.createdAt,
    this.color = Colors.blue,
    this.icon = Icons.alarm,
  });

  String get formattedTime {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'activity': activity,
        'hour': time.hour,
        'minute': time.minute,
        'createdAt': createdAt.millisecondsSinceEpoch,
        // FIX: Replaced .value with .toARGB32()
        'colorValue': color.toARGB32(),
        'iconCodePoint': icon.codePoint,
      };

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
        id: json['id'] ?? 0,
        day: json['day'] ?? 'Monday',
        activity: json['activity'] ?? 'Default Activity',
        time: TimeOfDay(
          hour: json['hour'] ?? 0, 
          minute: json['minute'] ?? 0
        ),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          json['createdAt'] ?? DateTime.now().millisecondsSinceEpoch
        ),
        // FIX: Replaced .value with .toARGB32()
        color: Color(json['colorValue'] ?? Colors.blue.toARGB32()),
        icon: IconData(
          json['iconCodePoint'] ?? Icons.alarm.codePoint, 
          fontFamily: 'MaterialIcons'
        ),
      );
}

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Modern Reminder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16))
          ),
        ),
      ),
      home: const ReminderApp(),
    );
  }
}

class ReminderApp extends StatefulWidget {
  const ReminderApp({super.key});
  
  @override
  State<ReminderApp> createState() => _ReminderAppState();
}

class _ReminderAppState extends State<ReminderApp> with WidgetsBindingObserver {
  String? selectedDay;
  TimeOfDay? selectedTime;
  String? selectedActivity;
  Color selectedColor = Colors.blue;
  IconData selectedIcon = Icons.alarm;
  List<Reminder> reminders = [];
  Timer? reminderTimer;
  // FIX: Changed to final as it is never reassigned
  final Set<int> _shownInAppAlerts = {};
  bool _isAddingReminder = false;

  final List<String> daysOfWeek = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  
  final Map<String, int> dayIndexMap = {
    'Monday': 1, 'Tuesday': 2, 'Wednesday': 3, 'Thursday': 4,
    'Friday': 5, 'Saturday': 6, 'Sunday': 7
  };
  
  final List<Map<String, dynamic>> activities = [
    {'name': 'Wake up', 'icon': Icons.wb_sunny, 'color': Colors.orange},
    {'name': 'Go to gym', 'icon': Icons.fitness_center, 'color': Colors.red},
    {'name': 'Breakfast', 'icon': Icons.breakfast_dining, 'color': Colors.amber},
    {'name': 'Meetings', 'icon': Icons.business_center, 'color': Colors.blue},
    {'name': 'Lunch', 'icon': Icons.lunch_dining, 'color': Colors.green},
    {'name': 'Quick nap', 'icon': Icons.hotel, 'color': Colors.purple},
    {'name': 'Go to library', 'icon': Icons.library_books, 'color': Colors.indigo},
    {'name': 'Dinner', 'icon': Icons.dinner_dining, 'color': Colors.deepOrange},
    {'name': 'Go to sleep', 'icon': Icons.bedtime, 'color': Colors.deepPurple},
  ];

  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _audioPlayer = AudioPlayer();
    _loadReminders();
    startReminderChecker();
  }

  @override
  void dispose() {
    reminderTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      startReminderChecker();
    } else {
      reminderTimer?.cancel();
    }
  }

  void startReminderChecker() {
    reminderTimer?.cancel();
    reminderTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      checkReminders();
    });
  }

  void checkReminders() {
    final now = DateTime.now();
    final currentTime = TimeOfDay.fromDateTime(now);

    for (final reminder in List<Reminder>.from(reminders)) {
      if (dayIndexMap[reminder.day] == now.weekday &&
          reminder.time.hour == currentTime.hour &&
          reminder.time.minute == currentTime.minute &&
          !_shownInAppAlerts.contains(reminder.id)) {
        _showInAppReminderNotification(reminder);
        HapticFeedback.heavyImpact();
        _shownInAppAlerts.add(reminder.id);
      }
    }
  }

  Future<void> _playChimeSound() async {
    try {
      await _audioPlayer.play(AssetSource('chime_sound.mp3'));
    } catch (e) {
      debugPrint('Error playing chime sound: $e');
    }
  }

  void _showInAppReminderNotification(Reminder reminder) async {
    if (!mounted) return;

    await _playChimeSound();

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  // FIX: Replaced deprecated withOpacity
                  color: reminder.color.withAlpha((255 * 0.1).round()),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(reminder.icon, color: reminder.color, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Reminder Alert',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reminder.activity,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 8),
                        Text(reminder.day, style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 8),
                        Text(reminder.formattedTime, style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: reminder.color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Got it!', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _loadReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? remindersString = prefs.getString('reminders');
      if (remindersString != null && mounted) {
        final List<dynamic> remindersJson = jsonDecode(remindersString);
        setState(() {
          reminders = remindersJson.map((json) => Reminder.fromJson(json)).toList();
          _sortReminders();
        });
      }
    } catch (e) {
      debugPrint('Error loading reminders: $e');
    }
  }

  Future<void> _saveReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('reminders', jsonEncode(reminders.map((r) => r.toJson()).toList()));
    } catch (e) {
      debugPrint('Error saving reminders: $e');
    }
  }

  void _sortReminders() {
    reminders.sort((a, b) {
      int dayCompare = (dayIndexMap[a.day] ?? 1).compareTo(dayIndexMap[b.day] ?? 1);
      if (dayCompare != 0) return dayCompare;
      double aTime = a.time.hour + a.time.minute / 60.0;
      double bTime = b.time.hour + b.time.minute / 60.0;
      return aTime.compareTo(bTime);
    });
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && mounted) {
      setState(() => selectedTime = picked);
    }
  }

  void _toggleAddingReminder() {
    setState(() {
      _isAddingReminder = !_isAddingReminder;
      if (!_isAddingReminder) {
        // Reset form
        selectedDay = null;
        selectedTime = null;
        selectedActivity = null;
        selectedColor = Colors.blue;
        selectedIcon = Icons.alarm;
      }
    });
  }

  void _addReminder() {
    if (selectedDay != null && selectedTime != null && selectedActivity != null) {
      final newReminder = Reminder(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        day: selectedDay!,
        time: selectedTime!,
        activity: selectedActivity!,
        createdAt: DateTime.now(),
        color: selectedColor,
        icon: selectedIcon,
      );

      setState(() {
        reminders.add(newReminder);
        _sortReminders();
      });

      _saveReminders();
      _toggleAddingReminder();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Reminder added successfully!'),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 8),
                Text('Please fill all fields'),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  void _deleteReminder(int index) {
    final deletedReminder = reminders[index];
    setState(() {
      reminders.removeAt(index);
    });
    _saveReminders();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.white),
              SizedBox(width: 8),
              Text('Reminder deleted'),
            ],
          ),
          backgroundColor: Colors.orange.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          action: SnackBarAction(
            label: 'Undo',
            textColor: Colors.white,
            onPressed: () {
              setState(() {
                reminders.insert(index, deletedReminder);
                _sortReminders();
              });
              _saveReminders();
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Daily Reminders',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.settings, color: Colors.grey.shade600),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Add Reminder Form
            if (_isAddingReminder) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Create New Reminder',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Day Selection
                      DropdownButtonFormField<String>(
                        value: selectedDay,
                        hint: const Text('Select day'),
                        decoration: InputDecoration(
                          labelText: 'Day of Week',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          prefixIcon: const Icon(Icons.calendar_today),
                        ),
                        items: daysOfWeek.map((String day) {
                          return DropdownMenuItem<String>(value: day, child: Text(day));
                        }).toList(),
                        onChanged: (String? newValue) => setState(() => selectedDay = newValue),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Time Selection
                      InkWell(
                        onTap: _selectTime,
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Time',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            prefixIcon: const Icon(Icons.access_time),
                          ),
                          child: Text(
                            selectedTime != null 
                                ? selectedTime!.format(context) 
                                : 'Select time',
                            style: TextStyle(
                              fontSize: 16,
                              color: selectedTime != null 
                                  ? Colors.black87 
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Activity Selection
                      DropdownButtonFormField<String>(
                        value: selectedActivity,
                        hint: const Text('Select activity'),
                        decoration: InputDecoration(
                          labelText: 'Activity',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          prefixIcon: const Icon(Icons.task),
                        ),
                        items: activities.map((activity) {
                          return DropdownMenuItem<String>(
                            value: activity['name'],
                            child: Row(
                              children: [
                                Icon(activity['icon'], size: 20, color: activity['color']),
                                const SizedBox(width: 8),
                                Text(activity['name']),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedActivity = newValue;
                            if (newValue != null) {
                              final activityData = activities.firstWhere(
                                (a) => a['name'] == newValue,
                                orElse: () => activities.first,
                              );
                              selectedColor = activityData['color'];
                              selectedIcon = activityData['icon'];
                            }
                          });
                        },
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _toggleAddingReminder,
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _addReminder,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6366F1),
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Add Reminder'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            
            // Reminders List Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Reminders',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    // FIX: Replaced deprecated withOpacity
                    color: const Color(0xFF6366F1).withAlpha((255 * 0.1).round()),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${reminders.length}',
                    style: const TextStyle(
                      color: Color(0xFF6366F1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Reminders List
            if (reminders.isEmpty)
              Center(
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.schedule,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No reminders yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the + button to create your first reminder',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reminders.length,
                itemBuilder: (context, index) {
                  final reminder = reminders[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Dismissible(
                      key: Key(reminder.id.toString()),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red.shade400,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      onDismissed: (direction) => _deleteReminder(index),
                      child: Card(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              // FIX: Replaced deprecated withOpacity
                              color: reminder.color.withAlpha((255 * 0.2).round()),
                              width: 1,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                // FIX: Replaced deprecated withOpacity
                                color: reminder.color.withAlpha((255 * 0.1).round()),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                reminder.icon,
                                color: reminder.color,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              reminder.activity,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    reminder.day,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Icon(
                                    Icons.access_time,
                                    size: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    reminder.formattedTime,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: PopupMenuButton(
                              icon: Icon(
                                Icons.more_vert,
                                color: Colors.grey.shade600,
                              ),
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text('Delete'),
                                    ],
                                  ),
                                ),
                              ],
                              onSelected: (value) {
                                if (value == 'delete') {
                                  _deleteReminder(index);
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleAddingReminder,
        backgroundColor: _isAddingReminder ? Colors.grey.shade600 : const Color(0xFF6366F1),
        foregroundColor: Colors.white,
        icon: Icon(_isAddingReminder ? Icons.close : Icons.add),
        label: Text(_isAddingReminder ? 'Cancel' : 'Add Reminder'),
      ),
    );
  }
}