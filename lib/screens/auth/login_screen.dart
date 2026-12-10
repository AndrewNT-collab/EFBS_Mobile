
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../app/theme.dart';

class LoginScreen extends StatelessWidget {
  final VoidCallback onContinueAsGuest;
  final VoidCallback onDiscordLogin;

  const LoginScreen({
    super.key,
    required this.onContinueAsGuest,
    required this.onDiscordLogin,
  });

  static Color get _background => EFBSTheme.background;
  static Color get _surface => EFBSTheme.surface;
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);
  static const Color _discord = Color(0xFF5865F2);

  void _showDiscordNotice(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: const Icon(
            Icons.construction_rounded,
            color: _accent,
            size: 34,
          ),
          title: const Text(
            'Discord Login',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Discord authentication is not available yet. '
                'You can continue as a Guest while this feature is being prepared.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _muted,
              height: 1.5,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'GOT IT',
                style: TextStyle(
                  color: _accent,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        children: [
          Positioned(
            top: -130,
            right: -120,
            child: _glowCircle(320),
          ),
          Positioned(
            bottom: -170,
            left: -130,
            child: _glowCircle(350),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: screenHeight - 100,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Spacer(),

                        // App branding
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: _surface,
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: _accent.withValues(alpha: 0.5),
                              width: 1.3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _accent.withValues(alpha: 0.10),
                                blurRadius: 28,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.factory_rounded,
                            color: _accent,
                            size: 48,
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'ENDFIELD',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'FACTORY BLUEPRINT SYSTEM',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _accent,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),

                        const SizedBox(height: 42),

                        // Welcome text
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'WELCOME, ENDFIELDER.',
                            style: TextStyle(
                              color: _accent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Your factory journey\nstarts here.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 29,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Explore factory blueprints, discover materials, '
                                'and plan your production layout.',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 13,
                              height: 1.6,
                            ),
                          ),
                        ),

                        const SizedBox(height: 34),

                        // Discord login
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: onDiscordLogin,
                            icon: const Icon(
                              FontAwesomeIcons.discord,
                              size: 20,
                            ),
                            label: const Text(
                              'CONTINUE WITH DISCORD',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _discord,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        // Guest access
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: OutlinedButton(
                            onPressed: onContinueAsGuest,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _accent,
                              side: BorderSide(
                                color: _accent.withValues(alpha: 0.65),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_outline_rounded, size: 20),
                                SizedBox(width: 10),
                                Text(
                                  'CONTINUE AS GUEST',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: _muted.withValues(alpha: 0.8),
                              size: 15,
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'Guest access lets you explore public content.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _muted.withValues(alpha: 0.85),
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const Spacer(),

                        const SizedBox(height: 30),
                        Text(
                          'ENDFIELD BLUEPRINT SYSTEM  •  MOBILE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.30),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'UNOFFICIAL COMMUNITY COMPANION',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.22),
                            fontSize: 8,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glowCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _accent.withValues(alpha: 0.035),
      ),
    );
  }
}
