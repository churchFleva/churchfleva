import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'authentication_model.dart';
export 'authentication_model.dart';

class AuthenticationWidget extends StatefulWidget {
  const AuthenticationWidget({super.key});

  static String routeName = 'Authentication';
  static String routePath = '/authentication';

  @override
  State<AuthenticationWidget> createState() => _AuthenticationWidgetState();
}

class _AuthenticationWidgetState extends State<AuthenticationWidget> {
  late AuthenticationModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AuthenticationModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          child: custom_widgets.Authentication(
            width: double.infinity,
            height: double.infinity,
            supabaseUrl: FFAppConstants.supabaseUrl,
            supabaseAnonKey: FFAppConstants.supabaseAnonKey,
            logoDarkMode:
                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/church-f-leva-6ksip8/assets/sg09w3plb268/givenpixels_1732595841016.jpeg',
            logoLightMode:
                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/church-f-leva-6ksip8/assets/sg09w3plb268/givenpixels_1732595841016.jpeg',
            googleLogo:
                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/church-f-leva-6ksip8/assets/a7szf2adx7aw/pnglogoGoogle-removebg-preview.png',
            onSigninSuccess: (accessToken, refreshToken, expiresAt, expiresIn,
                userId) async {},
            onSignupSuccess: (accessToken, refreshToken, expiresAt, expiresIn,
                userId, phone, email, username, authProvider) async {},
            onGoogleSignInSuccess: (accessToken, refreshToken, userId, email,
                displayName, expiresIn, expiresAt) async {},
            onGuestContinue: () async {},
            onEnglish: () async {},
            onKiswahili: () async {},
            onDarkMode: () async {},
            onLightMode: () async {},
            onClickTermsAndCondition: () async {},
          ),
        ),
      ),
    );
  }
}
