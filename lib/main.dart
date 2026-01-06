import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(MaterialApp(home: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const platform = MethodChannel("myapp/haptic");

  Future<void> _triggerHaptic() async {
    try {
      await platform.invokeMethod('performHaptic');
    } on PlatformException catch (e) {
      print("Failed to trigger haptic: ${e.message}");
    }
  }

  Future<void> sendKey(String key) async {
    final url = Uri.parse('http://192.168.0.117:5000/key');

    _triggerHaptic();

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'key': key}),
    );

    print(response.statusCode);
    print(response.body);

    await HapticFeedback.vibrate();
  }

  @override
  Widget build(BuildContext context) {
    return RemoteControlPage(sendKey: sendKey);
  }
}

class RemoteControlPage extends StatelessWidget {
  final Function(String) sendKey;

  const RemoteControlPage({super.key, required this.sendKey});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Remote',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -1,
                          ),
                        ),
                        Text(
                          'Living Room TV',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.settings_outlined,
                        color: Colors.white.withOpacity(0.8),
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Center(
                  child: Container(
                    constraints: BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // D-Pad Container
                        Container(
                          padding: EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 30,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // UP button
                              _RemoteButton(
                                icon: Icons.keyboard_arrow_up_rounded,
                                onPressed: () => sendKey("UP"),
                              ),

                              SizedBox(height: 16),

                              // LEFT, ENTER, RIGHT row
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _RemoteButton(
                                    icon: Icons.keyboard_arrow_left_rounded,
                                    onPressed: () => sendKey("LEFT"),
                                  ),
                                  SizedBox(width: 16),
                                  _RemoteButton(
                                    icon: Icons.circle,
                                    isCenter: true,
                                    onPressed: () => sendKey("ENTER"),
                                  ),
                                  SizedBox(width: 16),
                                  _RemoteButton(
                                    icon: Icons.keyboard_arrow_right_rounded,
                                    onPressed: () => sendKey("RIGHT"),
                                  ),
                                ],
                              ),

                              SizedBox(height: 16),

                              // DOWN button
                              _RemoteButton(
                                icon: Icons.keyboard_arrow_down_rounded,
                                onPressed: () => sendKey("DOWN"),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 32),

                        // Back button
                        _ActionButton(
                          icon: Icons.arrow_back_rounded,
                          label: 'Back',
                          onPressed: () => sendKey("ctrl,shift,2"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemoteButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isCenter;

  const _RemoteButton({
    required this.icon,
    required this.onPressed,
    this.isCenter = false,
  });

  @override
  State<_RemoteButton> createState() => _RemoteButtonState();
}

class _RemoteButtonState extends State<_RemoteButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 150),
        width: widget.isCenter ? 80 : 72,
        height: widget.isCenter ? 80 : 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient:
              widget.isCenter
                  ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF00d4ff), Color(0xFF0096ff)],
                  )
                  : null,
          color: widget.isCenter ? null : Colors.white.withOpacity(0.08),
          border: Border.all(
            color:
                widget.isCenter
                    ? Colors.transparent
                    : Colors.white.withOpacity(0.15),
            width: 1.5,
          ),
          boxShadow: [
            if (widget.isCenter)
              BoxShadow(
                color: Color(0xFF00d4ff).withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            if (_isPressed)
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
          ],
        ),
        transform: Matrix4.identity()..scale(_isPressed ? 0.95 : 1.0),
        child: Icon(
          widget.icon,
          color: Colors.white,
          size: widget.isCenter ? 32 : 36,
        ),
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
          boxShadow: [
            if (_isPressed)
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
          ],
        ),
        transform: Matrix4.identity()..scale(_isPressed ? 0.95 : 1.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, color: Colors.white.withOpacity(0.9), size: 24),
            SizedBox(width: 12),
            Text(
              widget.label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
