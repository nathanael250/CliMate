import 'package:flutter/material.dart';
import 'package:climate/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  String? _selectedCondition;
  String? _selectedSeverity;
  int _aqiThreshold = 100;
  bool _enableNotifications = true;
  bool _enableWeatherAlerts = true;
  bool _enablePollenAlerts = true;

  final List<String> _breathingConditions = [
    'Asthma',
    'COPD',
    'Allergies',
    'General Breathing Sensitivity',
    'None (Preventive)',
  ];

  final List<String> _severityLevels = [
    'Mild',
    'Moderate',
    'Severe',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A1E32), Color(0xFF01356B)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'CliMate',
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    TextButton(
                      onPressed: _skipSetup,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Title
                const Text(
                  'Let\'s Set Up Your Profile',
                  style: TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Help us personalize your experience',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                    fontWeight: FontWeight.w300,
                  ),
                ),

                const SizedBox(height: 40),

                // Breathing Condition Selection
                _buildSectionTitle('Breathing Condition'),
                const SizedBox(height: 15),
                ..._breathingConditions.map((condition) => _buildRadioOption(
                      condition,
                      _selectedCondition,
                      (value) {
                        setState(() {
                          _selectedCondition = value;
                          if (value == 'None (Preventive)') {
                            _selectedSeverity = null;
                          }
                        });
                      },
                    )),

                const SizedBox(height: 30),

                // Severity Level (only if condition is selected and not "None")
                if (_selectedCondition != null && _selectedCondition != 'None (Preventive)') ...[
                  _buildSectionTitle('Severity Level'),
                  const SizedBox(height: 15),
                  ..._severityLevels.map((severity) => _buildRadioOption(
                        severity,
                        _selectedSeverity,
                        (value) {
                          setState(() {
                            _selectedSeverity = value;
                          });
                        },
                      )),
                  const SizedBox(height: 30),
                ],

                // Air Quality Threshold
                _buildSectionTitle('Air Quality Threshold'),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15.0),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'AQI Alert Threshold',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          Text(
                            '$_aqiThreshold',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Slider(
                        value: _aqiThreshold.toDouble(),
                        min: 50,
                        max: 300,
                        divisions: 25,
                        activeColor: Colors.white,
                        inactiveColor: Colors.white30,
                        onChanged: (value) {
                          setState(() {
                            _aqiThreshold = value.round();
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildAqiLabel('Good', 50),
                          _buildAqiLabel('Moderate', 100),
                          _buildAqiLabel('Unhealthy', 200),
                          _buildAqiLabel('Hazardous', 300),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Notification Settings
                _buildSectionTitle('Notification Preferences'),
                const SizedBox(height: 15),
                _buildSwitchOption(
                  'Air Quality Alerts',
                  'Get notified about air quality conditions',
                  _enableNotifications,
                  (value) {
                    setState(() {
                      _enableNotifications = value;
                    });
                  },
                ),
                const SizedBox(height: 15),
                _buildSwitchOption(
                  'Weather Alerts',
                  'Get notified about weather changes',
                  _enableWeatherAlerts,
                  (value) {
                    setState(() {
                      _enableWeatherAlerts = value;
                    });
                  },
                ),
                const SizedBox(height: 15),
                _buildSwitchOption(
                  'Pollen Alerts',
                  'Get notified about pollen levels',
                  _enablePollenAlerts,
                  (value) {
                    setState(() {
                      _enablePollenAlerts = value;
                    });
                  },
                ),

                const SizedBox(height: 40),

                // Complete Setup Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _completeSetup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF01356B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                    ),
                    child: const Text(
                      'Complete Setup',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        color: Colors.white,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  Widget _buildRadioOption(
    String value,
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    final isSelected = value == selectedValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12.0),
        padding: const EdgeInsets.all(15.0),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15.0),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.white70,
                  width: 2,
                ),
                color: isSelected ? Colors.white : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: Color(0xFF01356B),
                    )
                  : null,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w400 : FontWeight.w300,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchOption(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15.0),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFF01356B),
            inactiveThumbColor: Colors.white70,
            inactiveTrackColor: Colors.white30,
          ),
        ],
      ),
    );
  }

  Widget _buildAqiLabel(String label, int value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$value',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }

  Future<void> _completeSetup() async {
    // Save user preferences to shared preferences
    final prefs = await SharedPreferences.getInstance();
    
    // Get current username
    final username = prefs.getString('current_username') ?? 'user';
    
    // Mark setup as completed for this user
    await prefs.setBool('setup_completed_$username', true);
    
    // Save user preferences with username prefix
    if (_selectedCondition != null) {
      await prefs.setString('breathing_condition_$username', _selectedCondition!);
    }
    if (_selectedSeverity != null) {
      await prefs.setString('severity_level_$username', _selectedSeverity!);
    }
    await prefs.setInt('aqi_threshold_$username', _aqiThreshold);
    await prefs.setBool('enable_notifications_$username', _enableNotifications);
    await prefs.setBool('enable_weather_alerts_$username', _enableWeatherAlerts);
    await prefs.setBool('enable_pollen_alerts_$username', _enablePollenAlerts);
    
    _navigateToHome();
  }

  Future<void> _skipSetup() async {
    // Mark setup as completed even if skipped
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('current_username') ?? 'user';
    await prefs.setBool('setup_completed_$username', true);
    
    _navigateToHome();
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }
}

