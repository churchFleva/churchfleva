import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'package:flutter/material.dart';
import 'onsplash_model.dart';
export 'onsplash_model.dart';

class OnsplashWidget extends StatefulWidget {
  const OnsplashWidget({super.key});

  static String routeName = 'onsplash';
  static String routePath = '/onsplash';

  @override
  State<OnsplashWidget> createState() => _OnsplashWidgetState();
}

class _OnsplashWidgetState extends State<OnsplashWidget> {
  late OnsplashModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => OnsplashModel());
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
        body: custom_widgets.OnSplashScreen(
          width: double.infinity,
          height: double.infinity,
          logoDarkMode:
              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/church-f-leva-6ksip8/assets/sg09w3plb268/givenpixels_1732595841016.jpeg',
          logoWhiteMode:
              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/church-f-leva-6ksip8/assets/sg09w3plb268/givenpixels_1732595841016.jpeg',
          churchName: 'KLPT',
          tagline: 'Kwa umoja na pamoja Tutatenda makuu',
          onloads: () async {
            await Future.delayed(
              Duration(
                milliseconds: 500,
              ),
            );

            context.pushNamed(HomePageWidget.routeName);
          },
        ),
      ),
    );
  }
}
