import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'package:flutter/material.dart';
import 'home_page_model.dart';
export 'home_page_model.dart';

class HomePageWidget extends StatefulWidget {
  const HomePageWidget({super.key});

  static String routeName = 'HomePage';
  static String routePath = '/homePage';

  @override
  State<HomePageWidget> createState() => _HomePageWidgetState();
}

class _HomePageWidgetState extends State<HomePageWidget> {
  late HomePageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => HomePageModel());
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
          child: custom_widgets.HomePage(
            width: double.infinity,
            height: double.infinity,
            userAvatarUrl:
                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/church-f-leva-6ksip8/assets/c8gsqfqkujpq/WhatsApp_Image_2026-01-31_at_10.56.29_AM.jpeg',
            churchName: 'KLPT Bethelehemu Boko',
            churchLogoUrl:
                'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/church-f-leva-6ksip8/assets/h6kf9q0c6amw/Full-color-transparent.png',
            profileComplete: true,
            hasAdminRole: true,
            isChurchVerified: false,
            semanticColor: FlutterFlowTheme.of(context).semantic,
            salutation: 'Shalom',
            onNavigateDrawer: () async {},
            onNavigateNotifications: () async {},
            onNavigateAuth: () async {},
            onNavigateCompleteProfile: () async {},
            onNavigateJoinChurch: () async {},
            onNavigateSermonDetail: (sermonId) async {},
            onNavigateSermonsAll: () async {},
            onNavigateEventDetail: (eventId) async {},
            onNavigateEventsAll: () async {},
            onNavigateNewsAll: () async {},
            onNavigateDirectory: () async {
              context.pushNamed(CompleteProfileWidget.routeName);
            },
            onNavigateEvangelism: () async {},
            onNavigateQuiz: () async {},
            onNavigateLibrary: () async {},
            onNavigateGiving: () async {},
            onNavigatePrayer: () async {},
            onNavigateAdmin: () async {},
            onNavigateWod: () async {},
            onShareWord: (text) async {},
            onNavigateHome: () async {
              context.pushNamed(HomePageWidget.routeName);
            },
            onNavigateCommunity: () async {
              context.pushNamed(OnsplashWidget.routeName);
            },
            onNavigateChat: () async {},
            onNavigateProfile: () async {
              context.pushNamed(HomePageWidget.routeName);
            },
            onNavigateNotificationSettings: () async {},
            onNavigatePrivacyPolicy: () async {},
            onNavigateSupport: () async {},
            onNavigateManagement: () async {},
            onNavigateSchedules: () async {},
            onLightMode: () async {
              setDarkModeSetting(context, ThemeMode.light);
            },
            onDarkMode: () async {
              setDarkModeSetting(context, ThemeMode.dark);
            },
            onKiswahili: () async {
              setAppLanguage(context, 'sw');
            },
            onEnglish: () async {
              setAppLanguage(context, 'en');
            },
          ),
        ),
      ),
    );
  }
}
