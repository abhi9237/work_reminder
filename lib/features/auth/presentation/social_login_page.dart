import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:work_reminder/features/alarm/presentation/set_alarm_page.dart';

class SocialLoginPage extends StatefulWidget {
  const SocialLoginPage({super.key});

  @override
  State<SocialLoginPage> createState() => _SocialLoginPageState();
}

class _SocialLoginPageState extends State<SocialLoginPage> {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initGoogleSignIn();
  }

  Future<void> _initGoogleSignIn() async {

      final data = await rootBundle.loadString(
        'assets/server/clent_secret.json',
      );

      final jsonResult = json.decode(data);

      // print(jsonResult);


    await _googleSignIn.initialize(
      serverClientId:
      jsonResult['installed']['serverClientId'],
    );
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _googleSignIn.signOut();
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      final authorization = await googleUser.authorizationClient.authorizeScopes(
        <String>[
          'email',
          'https://www.googleapis.com/auth/calendar',
        ],
      );

      final String accessToken = authorization.accessToken;

      if (!mounted) {
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => SetAlarmPage(accessToken: accessToken),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : InkWell(
                onTap: _login,
                child: const Icon(
                  Icons.g_mobiledata,
                  size: 80,
                ),
              ),
      ),
    );
  }
}
